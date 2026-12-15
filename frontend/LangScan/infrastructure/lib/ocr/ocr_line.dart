/// One recognized line of text with its position in the source image.
class OcrLine {
  OcrLine(
    this.text,
    this.score,
    this.left,
    this.top,
    this.right,
    this.bottom, {
    double? th,
    this.slope = 0,
  }) : textHeight = th ?? (bottom - top);

  final String text;
  final double score;
  final double left, top, right, bottom;
  final double textHeight;
  final double slope;
}