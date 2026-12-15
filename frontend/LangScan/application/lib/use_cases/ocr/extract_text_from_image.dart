import 'dart:io';

import 'package:domain/entities/ocr/ocr_cancellation.dart';
import 'package:domain/entities/ocr/ocr_image_result.dart';
import 'package:domain/entities/ocr/ocr_partial_result_exception.dart';
import 'package:domain/repositories/ocr/text_recognizer.dart';
import 'package:path/path.dart' as p;

/// Reads one image file and extracts its text. A broken image never throws
/// (except cancellation), it becomes a result with a [OcrImageResult.message],
/// so one bad image does not stop the rest of the batch.
class ExtractTextFromImage {
  ExtractTextFromImage(this._recognizer);

  final TextRecognizer _recognizer;

  Future<OcrImageResult> call(
    String path, {
    required OcrCancellation cancellation,
  }) async {
    final name = p.basename(path);
    try {
      final bytes = await File(path).readAsBytes();
      final text =
          await _recognizer.recognize(bytes, cancellation: cancellation);
      return OcrImageResult(name: name, text: text, message: '');
    } on OcrCancelledException {
      rethrow;
    } on OcrPartialResultException catch (e) {
      return OcrImageResult(name: name, text: e.text, message: e.message);
    } catch (e) {
      return OcrImageResult.failed(name, '$e');
    }
  }
}