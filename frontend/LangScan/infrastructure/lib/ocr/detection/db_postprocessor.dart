import 'dart:math' as math;
import 'dart:typed_data';

import 'package:infrastructure/ocr/ocr_box.dart';

/// DB detection post-processing: probability map -> rotated boxes
/// (connected components, min-area rectangle, unclip).
class DbPostprocessor {
  DbPostprocessor._();

  static const double detThresh = 0.3;
  static const double boxThresh = 0.5;
  static const double unclipRatio = 1.5;

  static List<math.Point<double>> _convexHull(List<math.Point<double>> pts) {
    pts.sort((a, b) => a.x != b.x ? a.x.compareTo(b.x) : a.y.compareTo(b.y));
    double cross(math.Point<double> o, math.Point<double> a, math.Point<double> b) =>
        (a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x);

    final lower = <math.Point<double>>[];
    for (final p in pts) {
      while (lower.length >= 2 &&
          cross(lower[lower.length - 2], lower.last, p) <= 0) {
        lower.removeLast();
      }
      lower.add(p);
    }
    final upper = <math.Point<double>>[];
    for (final p in pts.reversed) {
      while (upper.length >= 2 &&
          cross(upper[upper.length - 2], upper.last, p) <= 0) {
        upper.removeLast();
      }
      upper.add(p);
    }
    lower.removeLast();
    upper.removeLast();
    return [...lower, ...upper];
  }

  static List<OcrBox> boxes(
    Float32List prob,
    int w,
    int h,
    double sx,
    double sy,
  ) {
    final visited = Uint8List(w * h);
    final stack = Int32List(w * h);
    final rowMin = Int32List(h)..fillRange(0, h, 1 << 30);
    final rowMax = Int32List(h)..fillRange(0, h, -1);
    final boxes = <OcrBox>[];

    for (int start = 0; start < w * h; start++) {
      if (visited[start] == 1 || prob[start] <= detThresh) continue;

      int sp = 0;
      stack[sp++] = start;
      visited[start] = 1;
      int minX = w, minY = h, maxX = 0, maxY = 0, n = 0;
      double sum = 0;

      while (sp > 0) {
        final p = stack[--sp];
        final x = p % w, y = p ~/ w;
        n++;
        sum += prob[p];
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
        if (x < rowMin[y]) rowMin[y] = x;
        if (x > rowMax[y]) rowMax[y] = x;

        if (x > 0 && visited[p - 1] == 0 && prob[p - 1] > detThresh) {
          visited[p - 1] = 1;
          stack[sp++] = p - 1;
        }
        if (x < w - 1 && visited[p + 1] == 0 && prob[p + 1] > detThresh) {
          visited[p + 1] = 1;
          stack[sp++] = p + 1;
        }
        if (y > 0 && visited[p - w] == 0 && prob[p - w] > detThresh) {
          visited[p - w] = 1;
          stack[sp++] = p - w;
        }
        if (y < h - 1 && visited[p + w] == 0 && prob[p + w] > detThresh) {
          visited[p + w] = 1;
          stack[sp++] = p + w;
        }
      }

      // Hull points: the extreme pixels of every row of the component.
      final pts = <math.Point<double>>[];
      for (int y = minY; y <= maxY; y++) {
        if (rowMax[y] >= 0) {
          final lx = rowMin[y].toDouble();
          final rx = rowMax[y] + 1.0;
          pts.add(math.Point(lx, y.toDouble()));
          pts.add(math.Point(lx, y + 1.0));
          pts.add(math.Point(rx, y.toDouble()));
          pts.add(math.Point(rx, y + 1.0));
        }
        rowMin[y] = 1 << 30;
        rowMax[y] = -1;
      }

      final bw = (maxX - minX + 1).toDouble();
      final bh = (maxY - minY + 1).toDouble();
      if (n < 10 || math.min(bw, bh) < 3) continue;
      if (sum / n < boxThresh) continue;

      final hull = _convexHull(pts);
      if (hull.length < 3) continue;

      // Min-area rect: try the direction of every hull edge.
      var bestArea = double.infinity;
      var bux = 1.0, buy = 0.0;
      for (int i = 0; i < hull.length; i++) {
        final a = hull[i], b = hull[(i + 1) % hull.length];
        final ex = b.x - a.x, ey = b.y - a.y;
        final len = math.sqrt(ex * ex + ey * ey);
        if (len < 1e-6) continue;
        final ux = ex / len, uy = ey / len;
        var minU = double.infinity, maxU = -double.infinity;
        var minV = double.infinity, maxV = -double.infinity;
        for (final q in hull) {
          final pu = q.x * ux + q.y * uy;
          final pv = -q.x * uy + q.y * ux;
          if (pu < minU) minU = pu;
          if (pu > maxU) maxU = pu;
          if (pv < minV) minV = pv;
          if (pv > maxV) maxV = pv;
        }
        final area = (maxU - minU) * (maxV - minV);
        if (area < bestArea) {
          bestArea = area;
          bux = ux;
          buy = uy;
        }
      }

      // Normalize: the u axis must be roughly horizontal and point right.
      var ux = bux, uy = buy;
      if (ux.abs() < uy.abs()) {
        final tx = -uy, ty = ux;
        ux = tx;
        uy = ty;
      }
      if (ux < 0) {
        ux = -ux;
        uy = -uy;
      }

      var minU = double.infinity, maxU = -double.infinity;
      var minV = double.infinity, maxV = -double.infinity;
      for (final q in hull) {
        final pu = q.x * ux + q.y * uy;
        final pv = -q.x * uy + q.y * ux;
        if (pu < minU) minU = pu;
        if (pu > maxU) maxU = pu;
        if (pv < minV) minV = pv;
        if (pv > maxV) maxV = pv;
      }

      final rw = maxU - minU, rh = maxV - minV;
      if (math.min(rw, rh) < 3) continue;

      // DB returns a shrunk text kernel, so it is expanded (unclip).
      final d = rw * rh * unclipRatio / (2 * (rw + rh));
      minU -= d;
      maxU += d;
      minV -= d;
      maxV += d;

      List<double> corner(double u, double v) {
        final x = u * ux - v * uy;
        final y = u * uy + v * ux;
        return [x * sx, y * sy];
      }

      final tl = corner(minU, minV);
      final tr = corner(maxU, minV);
      final br = corner(maxU, maxV);
      final bl = corner(minU, maxV);
      boxes.add(OcrBox([
        tl[0], tl[1], tr[0], tr[1], br[0], br[1], bl[0], bl[1], //
      ]));
    }
    return boxes;
  }
}