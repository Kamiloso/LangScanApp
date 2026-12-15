//an error happened midway through the extraction, but part of the text
//was already recognized and must not be lost
class OcrPartialResultException implements Exception {
  const OcrPartialResultException({required this.text, required this.message});

  final String text;
  final String message;

  @override
  String toString() => message;
}