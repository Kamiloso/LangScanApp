import 'package:infrastructure/ocr/inference/onnx_session.dart';

abstract interface class OnnxSessionFactory {
  Future<OnnxSession> create(String modelPath);
}