import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:infrastructure/ocr/decoding/ocr_image_state.dart';
import 'package:infrastructure/ocr/detection/db_postprocessor.dart';
import 'package:infrastructure/ocr/ocr_box.dart';
import 'package:infrastructure/ocr/rec_crop_prepare.dart';

typedef DetInput = ({
  Float32List data,
  int w,
  int h,
  double sx,
  double sy,
  int iw,
  int ih,
});

/// Long-living isolate doing the heavy image work (decoding, resizing,
/// post-processing, cropping) so the UI thread stays free.
class OcrWorker {
  OcrWorker._(this._isolate, this._send, this._recv, this._pending);

  final Isolate _isolate;
  final SendPort _send;
  final ReceivePort _recv;
  final Map<int, Completer<Object?>> _pending;
  int _nextId = 0;

  static Future<OcrWorker> spawn() async {
    final recv = ReceivePort();
    final ready = Completer<SendPort>();
    final pending = <int, Completer<Object?>>{};
    recv.listen((dynamic m) {
      if (m is SendPort) {
        ready.complete(m);
        return;
      }
      final msg = m as List;
      final c = pending.remove(msg[0] as int);
      if (c == null) return;
      if (msg[1] == true) {
        c.complete(msg[2]);
      } else {
        c.completeError(StateError(msg[2] as String));
      }
    });
    final isolate = await Isolate.spawn(_workerMain, recv.sendPort);
    final send = await ready.future;
    return OcrWorker._(isolate, send, recv, pending);
  }

  // ---- typed API ----

  /// Decodes the image in the worker and returns the detection tensor.
  Future<DetInput> prepare(Uint8List bytes, int side, double upscale) async =>
      _toDetInput((await _call('prep', [
        TransferableTypedData.fromList([bytes]),
        side,
        upscale,
      ])) as List);

  /// Detection tensor of the already decoded image (second, bigger pass).
  Future<DetInput> redetect(int side, double upscale) async =>
      _toDetInput((await _call('redet', [side, upscale])) as List);

  Future<List<OcrBox>> postprocess(
    Float32List prob,
    int w,
    int h,
    double sx,
    double sy,
  ) async {
    final raw = (await _call('post', [
      TransferableTypedData.fromList([prob]),
      w,
      h,
      sx,
      sy,
    ])) as List;
    return raw.map((e) => OcrBox(List<double>.from(e as List))).toList();
  }

  Future<List<RecInput?>> crops(List<List<double>> corners) async {
    final raw = (await _call('crops', [corners])) as List;
    return raw.map<RecInput?>((e) {
      if (e == null) return null;
      final l = e as List;
      return (
        data: (l[0] as TransferableTypedData).materialize().asFloat32List(),
        w: l[1] as int,
      );
    }).toList();
  }

  Future<void> clear() => _call('clear', []);

  void dispose() {
    _isolate.kill(priority: Isolate.immediate);
    _recv.close();
  }

  // ---- internals ----

  static DetInput _toDetInput(List r) => (
        data: (r[0] as TransferableTypedData).materialize().asFloat32List(),
        w: r[1] as int,
        h: r[2] as int,
        sx: r[3] as double,
        sy: r[4] as double,
        iw: r[5] as int,
        ih: r[6] as int,
      );

  Future<dynamic> _call(String op, List<Object?> args) {
    final id = _nextId++;
    final c = Completer<Object?>();
    _pending[id] = c;
    _send.send([id, op, args]);
    return c.future;
  }
}

// ---------------------------------------------------------------- isolate

void _workerMain(SendPort main) {
  final port = ReceivePort();
  main.send(port.sendPort);
  port.listen((dynamic m) {
    final msg = m as List;
    final id = msg[0] as int;
    try {
      main.send([id, true, _handle(msg[1] as String, msg[2] as List)]);
    } catch (e, st) {
      main.send([id, false, '$e\n$st']);
    }
  });
}

Object? _handle(String op, List args) {
  switch (op) {
    case 'prep':
      {
        final bytes =
            (args[0] as TransferableTypedData).materialize().asUint8List();
        OcrImageState.decode(bytes);
        return OcrImageState.detectionTensor(args[1] as int, args[2] as double);
      }
    case 'redet':
      return OcrImageState.detectionTensor(args[0] as int, args[1] as double);
    case 'post':
      {
        final prob =
            (args[0] as TransferableTypedData).materialize().asFloat32List();
        final boxes = DbPostprocessor.boxes(
          prob,
          args[1] as int,
          args[2] as int,
          args[3] as double,
          args[4] as double,
        );
        return boxes.map((b) => b.p).toList();
      }
    case 'crops':
      {
        final corners = (args[0] as List)
            .map((e) => List<double>.from(e as List))
            .toList();
        return corners.map((p) {
          final r = RecCropPreparer.prepare(
            OcrImageState.luminance,
            OcrImageState.width,
            OcrImageState.height,
            p,
          );
          if (r == null) return null;
          return [TransferableTypedData.fromList([r.data]), r.w];
        }).toList();
      }
    case 'clear':
      OcrImageState.clear();
      return null;
  }
  throw StateError('Unknown op: $op');
}