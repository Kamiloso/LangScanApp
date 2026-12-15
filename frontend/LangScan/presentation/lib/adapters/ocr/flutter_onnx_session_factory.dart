import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:infrastructure/ocr/inference/onnx_session.dart';
import 'package:infrastructure/ocr/inference/onnx_session_factory.dart';
import 'package:presentation/adapters/ocr/flutter_onnx_session.dart';

class FlutterOnnxSessionFactory implements OnnxSessionFactory {
  static const bool _useCoreMl = false;
  static const bool _useXnnpack = false; // Android: set true and test

  final OnnxRuntime _ort = OnnxRuntime();

  OrtSessionOptions _options() {
    final threads = math.max(2, math.min(4, Platform.numberOfProcessors ~/ 2));
    return OrtSessionOptions(
      intraOpNumThreads: threads,
      providers: [
        if (Platform.isAndroid && _useXnnpack) OrtProvider.XNNPACK,
        if (Platform.isIOS && _useCoreMl) OrtProvider.CORE_ML,
        OrtProvider.CPU,
      ],
    );
  }

  @override
  Future<OnnxSession> create(String modelPath) async {
    final session = await _ort.createSession(modelPath, options: _options());
    return FlutterOnnxSession(session);
  }
}