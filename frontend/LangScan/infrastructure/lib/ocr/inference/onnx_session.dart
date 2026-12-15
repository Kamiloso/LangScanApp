import 'dart:typed_data';

/// First output tensor of a model run, flattened, with its shape.
typedef OnnxOutput = ({Float32List data, List<int> shape});

/// One loaded ONNX model. The implementation lives in the Flutter project
/// (flutter_onnxruntime is a Flutter plugin, so this package cannot use it).
abstract interface class OnnxSession {
  Future<OnnxOutput> run(String inputName, Float32List data, List<int> shape);

  Future<void> close();
}