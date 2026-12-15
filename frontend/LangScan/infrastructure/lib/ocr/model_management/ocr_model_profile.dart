import 'dart:io' show Platform;

/// Which models and detection settings to use. Desktop uses the heavy
/// models and falls back to the light ones if they cannot be loaded.
class OcrModelProfile {
  const OcrModelProfile({
    required this.name,
    required this.detAsset,
    required this.recAsset,
    required this.dictAsset,
    required this.detSide1,
    required this.detUpscale1,
    required this.detSide2,
    required this.detUpscale2,
    required this.recBatch,
    this.fallback,
  });

  final String name;
  final String detAsset;
  final String recAsset;
  final String dictAsset;

  /// First (cheap) and second (bigger, only for small text) detection pass.
  final int detSide1;
  final double detUpscale1;
  final int detSide2;
  final double detUpscale2;

  final int recBatch;
  final OcrModelProfile? fallback;

  static const String _dict = 'assets/models/ppocrv6_dict.txt';

  static const OcrModelProfile mobile = OcrModelProfile(
    name: 'mobile',
    detAsset: 'assets/models/ch_PP-OCRv4_det_infer.onnx',
    recAsset: 'assets/models/PP-OCRv6_small_rec_infer.onnx',
    dictAsset: _dict,
    detSide1: 960,
    detUpscale1: 1.25,
    detSide2: 1280,
    detUpscale2: 1.6,
    recBatch: 4,
  );

  static const OcrModelProfile desktop = OcrModelProfile(
    name: 'desktop',
    detAsset: 'assets/models/PP-OCRv6_medium_det_infer.onnx',
    recAsset: 'assets/models/PP-OCRv6_medium_rec_infer.onnx',
    dictAsset: _dict,
    detSide1: 960,
    detUpscale1: 1.25,
    detSide2: 1600,
    detUpscale2: 2.0,
    recBatch: 8,
    fallback: mobile,
  );

  static OcrModelProfile forPlatform() =>
      (Platform.isAndroid || Platform.isIOS) ? mobile : desktop;
}