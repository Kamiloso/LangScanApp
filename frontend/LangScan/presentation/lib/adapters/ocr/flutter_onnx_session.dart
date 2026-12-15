import 'dart:typed_data';

import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:infrastructure/ocr/inference/onnx_session.dart';

class FlutterOnnxSession implements OnnxSession {
  FlutterOnnxSession(this._session);

  final OrtSession _session;

  @override
  Future<OnnxOutput> run(
    String inputName,
    Float32List data,
    List<int> shape,
  ) async {
    final input = await OrtValue.fromList(data, shape);
    final out = await _session.run({inputName: input});
    await input.dispose();

    final first = out.values.first;
    final outShape = first.shape;
    final flat = await first.asFlattenedList();
    for (final v in out.values) {
      await v.dispose();
    }
    return (data: _toFloat32(flat), shape: outShape);
  }

  @override
  Future<void> close() => _session.close(); // if your package version names this differently, fix it

  /// List<dynamic> -> Float32List (fast path + fallback).
  static Float32List _toFloat32(List<dynamic> flat) {
    try {
      return Float32List.fromList(flat.cast<double>());
    } catch (_) {
      final o = Float32List(flat.length);
      for (var i = 0; i < flat.length; i++) {
        o[i] = (flat[i] as num).toDouble();
      }
      return o;
    }
  }
}