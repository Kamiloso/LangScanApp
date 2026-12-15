import 'dart:typed_data';
import 'package:domain/entities/ocr/ocr_cancellation.dart';

abstract interface class TextRecognizer {
  bool get isReady;

  /// Safe to call many times (and concurrently), loads the models once.
  Future<void> initialize();

  /// Returns the extracted text.
  /// Throws [OcrCancelledException] when cancelled and
  /// [OcrPartialResultException] when an error stopped the extraction
  /// midway (the text found until then is inside the exception).
  Future<String> recognize(
    Uint8List imageBytes, {
    OcrCancellation? cancellation,
  });

  Future<void> dispose();
}