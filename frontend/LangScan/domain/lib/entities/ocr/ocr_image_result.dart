//during OCR if an error happened midway than we have the extracted text we already have, but also
//a way to communicate with the user via [message]
class OcrImageResult {
  const OcrImageResult({required this.name, required this.text, required this.message});
  const OcrImageResult.failed(this.name, this.message) : text = '';

  final String name;
  final String text;
  final String message;
}