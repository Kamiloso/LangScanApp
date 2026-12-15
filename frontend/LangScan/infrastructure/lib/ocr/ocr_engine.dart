import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:domain/entities/ocr/ocr_cancellation.dart';
import 'package:domain/entities/ocr/ocr_partial_result_exception.dart';
import 'package:domain/repositories/ocr/text_recognizer.dart';
import 'package:infrastructure/ocr/ctc_decoder.dart';
import 'package:infrastructure/ocr/inference/onnx_session.dart';
import 'package:infrastructure/ocr/inference/onnx_session_factory.dart';
import 'package:infrastructure/ocr/model_management/ocr_model_manager.dart';
import 'package:infrastructure/ocr/model_management/ocr_model_profile.dart';
import 'package:infrastructure/ocr/ocr_box.dart';
import 'package:infrastructure/ocr/ocr_line.dart';
import 'package:infrastructure/ocr/ocr_text_layout.dart';
import 'package:infrastructure/ocr/ocr_worker.dart';
import 'package:infrastructure/ocr/rec_crop_prepare.dart';

typedef _Det = ({List<OcrBox> boxes, int iw, int ih, double sx});

/// PP-OCR (detection + recognition) on ONNX Runtime.
/// Calls are queued, because the worker holds the state of one image.
///
/// Everything platform specific is injected (ONNX sessions, assets and the
/// support directory), so this package stays pure Dart.
class OcrEngine implements TextRecognizer {
  OcrEngine({
    required OcrModelProfile profile,
    required OnnxSessionFactory sessions,
    required AssetLoader loadAsset,
    required DirectoryProvider getSupportDirectory,
  })  : _preferred = profile,
        _profile = profile,
        _sessions = sessions,
        _loadAsset = loadAsset,
        _getSupportDirectory = getSupportDirectory;

  final OcrModelProfile _preferred;
  final OnnxSessionFactory _sessions;
  final AssetLoader _loadAsset;
  final DirectoryProvider _getSupportDirectory;
  OcrModelProfile _profile;

  OnnxSession? _det;
  OnnxSession? _rec;
  OcrWorker? _worker;
  CtcDecoder? _decoder;

  bool _ready = false;
  bool _dictChecked = false;
  Future<void>? _initFuture;
  Future<void> _tail = Future.value();

  static const String _inputName = 'x';
  static const String _cancelledMessage = 'OCR cancelled';

  static const double _smallTextPx = 14; // median text height in det scale
  static const int _cropChunk = 32;
  static const double _dropScore = 0.4;
  static const bool _debugTiming = true;

  @override
  bool get isReady => _ready;

  /// Profile actually in use (can be the fallback of the preferred one).
  OcrModelProfile get profile => _profile;

  void _log(String message) => developer.log(message, name: 'OcrEngine');

  // ---------------------------------------------------------------- setup

  @override
  Future<void> initialize() => _initFuture ??= _initializeOnce();

  Future<void> _initializeOnce() async {
    try {
      await _loadWithFallback();
    } catch (_) {
      _initFuture = null; // allow a retry
      rethrow;
    }
  }

  /// Tries the preferred profile, then its lighter fallbacks.
  Future<void> _loadWithFallback() async {
    OcrModelProfile? profile = _preferred;
    Object? lastError;
    while (profile != null) {
      try {
        await _load(profile);
        _profile = profile;
        _ready = true;
        _log('Profile in use: ${profile.name}');
        return;
      } catch (e) {
        lastError = e;
        _log('Profile "${profile.name}" failed: $e');
        await _releaseSessions();
        profile = profile.fallback;
      }
    }
    throw StateError('Could not load OCR models: $lastError');
  }

  Future<void> _load(OcrModelProfile profile) async {
    final detPath = await OcrModelManager.modelPath(
      profile.detAsset,
      loadAsset: _loadAsset,
      getSupportDirectory: _getSupportDirectory,
    );
    final recPath = await OcrModelManager.modelPath(
      profile.recAsset,
      loadAsset: _loadAsset,
      getSupportDirectory: _getSupportDirectory,
    );
    _det = await _sessions.create(detPath);
    _rec = await _sessions.create(recPath);

    final dictData = await _loadAsset(profile.dictAsset);
    final raw = utf8.decode(
      dictData.buffer.asUint8List(dictData.offsetInBytes, dictData.lengthInBytes),
    );
    final chars = const LineSplitter().convert(raw).where((l) => l.isNotEmpty);
    _decoder = CtcDecoder(['', ...chars, ' ']);
    _dictChecked = false;

    _worker ??= await OcrWorker.spawn();
  }

  Future<void> _releaseSessions() async {
    await _det?.close();
    await _rec?.close();
    _det = null;
    _rec = null;
  }

  @override
  Future<void> dispose() async {
    _worker?.dispose();
    _worker = null;
    await _releaseSessions();
    _ready = false;
    _initFuture = null;
  }

  // ------------------------------------------------------------ pipeline

  @override
  Future<String> recognize(
    Uint8List imageBytes, {
    OcrCancellation? cancellation,
  }) {
    final c = Completer<String>();
    _tail = _tail.then((_) async {
      try {
        cancellation?.throwIfCancelled(_cancelledMessage);

        // filled while the extraction runs, so an error midway
        // does not lose the lines recognized until then
        final collected = <(int, OcrLine)>[];
        try {
          await _collectLines(imageBytes, cancellation, collected);
        } on OcrCancelledException {
          rethrow;
        } catch (e) {
          if (collected.isEmpty) rethrow;
          throw OcrPartialResultException(
            text: _compose(collected),
            message: '$e',
          );
        }
        c.complete(_compose(collected));
      } catch (e, st) {
        c.completeError(e, st);
      }
    });
    return c.future;
  }

  String _compose(List<(int, OcrLine)> collected) {
    final sorted = [...collected]..sort((a, b) => a.$1.compareTo(b.$1));
    return OcrTextLayout.compose(sorted.map((e) => e.$2).toList());
  }

  Future<void> _collectLines(
    Uint8List imageBytes,
    OcrCancellation? cancel,
    List<(int, OcrLine)> out,
  ) async {
    final worker = _worker;
    if (!_ready || _det == null || _rec == null || worker == null) {
      throw StateError('OCR engine is not initialized');
    }

    final profile = _profile;
    final sw = Stopwatch()..start();
    try {
      // 1. Detection: cheap pass first, a bigger one only for small text.
      var d = await _detect(imageBytes, profile.detSide1, profile.detUpscale1);
      cancel?.throwIfCancelled(_cancelledMessage);
      if (_wantSecondPass(d)) {
        final d2 = await _detect(null, profile.detSide2, profile.detUpscale2);
        if (d2.boxes.length >= d.boxes.length) d = d2;
        cancel?.throwIfCancelled(_cancelledMessage);
      }
      final boxes = d.boxes;
      final detMs = sw.elapsedMilliseconds;
      if (boxes.isEmpty) return;

      boxes.sort((a, b) => a.t.compareTo(b.t));
      final iw = d.iw, ih = d.ih;

      // 2. Recognition: sort by aspect ratio (little padding in a batch).
      //    The worker cuts crops, and the next chunk is prepared while
      //    ORT computes the current one.
      final order = List<int>.generate(boxes.length, (i) => i)
        ..sort((a, b) => boxes[a].aspect.compareTo(boxes[b].aspect));
      final chunks = <List<int>>[];
      for (var s = 0; s < order.length; s += _cropChunk) {
        chunks.add(order.sublist(s, math.min(s + _cropChunk, order.length)));
      }

      Future<List<RecInput?>> fetch(List<int> idx) =>
          worker.crops(idx.map((i) => boxes[i].p).toList());

      final letterOrDigit = RegExp(r'[\p{L}\p{N}]', unicode: true);
      var next = fetch(chunks.first);

      for (var ci = 0; ci < chunks.length; ci++) {
        final idx = chunks[ci];
        final crops = await next;
        if (ci + 1 < chunks.length) next = fetch(chunks[ci + 1]);

        final valid = <int>[
          for (var k = 0; k < idx.length; k++)
            if (crops[k] != null) k
        ]..sort((a, b) => crops[a]!.w.compareTo(crops[b]!.w));

        for (var s = 0; s < valid.length; s += profile.recBatch) {
          cancel?.throwIfCancelled(_cancelledMessage);
          final part =
              valid.sublist(s, math.min(s + profile.recBatch, valid.length));
          final res = await _recognizeBatch(part.map((k) => crops[k]!).toList());

          for (var q = 0; q < part.length; q++) {
            final bi = idx[part[q]];
            final b = boxes[bi];
            final r = res[q];
            final dropped = r.$1.trim().isEmpty ||
                r.$2 < _dropScore ||
                (!letterOrDigit.hasMatch(r.$1) && r.$2 < 0.85);
            if (dropped) continue;

            out.add((
              bi,
              OcrLine(
                r.$1,
                r.$2,
                b.l.clamp(0, iw).toDouble(),
                b.t.clamp(0, ih).toDouble(),
                b.r.clamp(0, iw).toDouble(),
                b.b.clamp(0, ih).toDouble(),
                th: b.textH,
                slope: b.slope,
              )
            ));
          }
        }
      }

      if (_debugTiming) {
        _log('[${profile.name}] det=${detMs}ms, '
            'rec=${sw.elapsedMilliseconds - detMs}ms, '
            'boxes=${boxes.length}, kept=${out.length}');
      }
    } finally {
      await worker.clear();
    }
  }

  /// Detection. [bytes] != null decodes the image in the worker,
  /// null reuses the decoded one (second pass in a bigger scale).
  Future<_Det> _detect(Uint8List? bytes, int side, double upscale) async {
    final worker = _worker!;
    final input = bytes != null
        ? await worker.prepare(bytes, side, upscale)
        : await worker.redetect(side, upscale);

    final out = await _det!.run(
      _inputName,
      input.data,
      [1, 3, input.h, input.w],
    );
    final shape = out.shape; // [1,1,H,W]
    final pw = shape[3], ph = shape[2];

    final boxes = await worker.postprocess(
      out.data,
      pw,
      ph,
      input.sx * input.w / pw,
      input.sy * input.h / ph,
    );
    return (boxes: boxes, iw: input.iw, ih: input.ih, sx: input.sx);
  }

  bool _wantSecondPass(_Det d) {
    final p = _profile;
    final longest = math.max(d.iw, d.ih);
    final r1 = math.min(p.detUpscale1, p.detSide1 / longest);
    final r2 = math.min(p.detUpscale2, p.detSide2 / longest);
    if (r2 < r1 * 1.15) return false; // the second pass would change nothing
    if (d.boxes.length < 3) return true;
    final hs = d.boxes.map((b) => b.textH / d.sx).toList()..sort();
    return hs[hs.length ~/ 2] < _smallTextPx;
  }

  // --------------------------------------------------------- recognition

  /// Batch: crops (1 channel) are padded to the widest one in the group
  /// and sent as one tensor [B, 3, 48, maxW].
  Future<List<(String, double)>> _recognizeBatch(List<RecInput> items) async {
    const height = RecCropPreparer.height;
    try {
      final b = items.length;
      final maxW = items.map((e) => e.w).reduce(math.max);
      final plane = height * maxW;
      final data = Float32List(b * 3 * plane); // zeros = padding

      for (var i = 0; i < b; i++) {
        final src = items[i];
        for (var c = 0; c < 3; c++) {
          final base = (i * 3 + c) * plane;
          for (var y = 0; y < height; y++) {
            final dst = base + y * maxW;
            data.setRange(dst, dst + src.w, src.data, y * src.w);
          }
        }
      }

      final out = await _rec!.run(_inputName, data, [b, 3, height, maxW]);
      final shape = out.shape; // [B, T, C]
      final decoder = _decoder!;

      if (!_dictChecked) {
        _dictChecked = true;
        if (shape[2] != decoder.classCount) {
          _log('DICT MISMATCH: model classes=${shape[2]}, '
              'dict=${decoder.classCount}');
        } else {
          _log('Dict OK: ${decoder.classCount} classes');
        }
      }

      final t = shape[1], cls = shape[2];
      return [
        for (var i = 0; i < b; i++) decoder.decode(out.data, i * t * cls, t, cls),
      ];
    } catch (e) {
      // A model without a dynamic batch: recognize one by one.
      if (items.length == 1) rethrow;
      _log('Batch rec failed ($e), falling back to single');
      final res = <(String, double)>[];
      for (final it in items) {
        res.addAll(await _recognizeBatch([it]));
      }
      return res;
    }
  }
}