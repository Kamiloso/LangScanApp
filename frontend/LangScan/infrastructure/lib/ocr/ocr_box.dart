import 'dart:math' as math;

/// Rotated text box: 4 corners (TL, TR, BR, BL) as x,y pairs.
class OcrBox {
  OcrBox(this.p);
  final List<double> p;

  double get l => math.min(math.min(p[0], p[2]), math.min(p[4], p[6]));
  double get r => math.max(math.max(p[0], p[2]), math.max(p[4], p[6]));
  double get t => math.min(math.min(p[1], p[3]), math.min(p[5], p[7]));
  double get b => math.max(math.max(p[1], p[3]), math.max(p[5], p[7]));

  double get textH {
    final dx = p[6] - p[0], dy = p[7] - p[1];
    return math.sqrt(dx * dx + dy * dy);
  }

  /// Width to height ratio (used to sort crops into similar batches).
  double get aspect {
    final w = math.sqrt(math.pow(p[2] - p[0], 2) + math.pow(p[3] - p[1], 2));
    final h = textH;
    return h < 1e-6 ? 1.0 : w / h;
  }

  double get slope {
    final dx = p[2] - p[0];
    if (dx.abs() < 1e-6) return 0;
    return ((p[3] - p[1]) / dx).clamp(-0.35, 0.35).toDouble();
  }
}