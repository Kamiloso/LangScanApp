import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:infrastructure/ocr/decoding/image_rgb.dart';

/// One crop for recognition: ONE channel, 48 x w.
typedef RecInput = ({Float32List data, int w});

class RecCropPreparer {
  RecCropPreparer._();

  static const int height = 48;
  static const int maxWidth = 2048;

  /// Cuts out a rotated rectangle, straightens it, stretches the contrast,
  /// inverts light-on-dark text and scales it to height 48 px.
  /// Returns a single channel (the 3 channels are identical and are
  /// duplicated when the batch is assembled).
  static RecInput? prepare(Uint8List lum, int iw, int ih, List<double> p) {
    final ux = p[2] - p[0], uy = p[3] - p[1]; // TL -> TR
    final vx = p[6] - p[0], vy = p[7] - p[1]; // TL -> BL
    final cw = math.sqrt(ux * ux + uy * uy).round();
    final ch = math.sqrt(vx * vx + vy * vy).round();
    if (cw < 6 || ch < 6) return null;

    final gray = Uint8List(cw * ch);
    final hist = List<int>.filled(256, 0);

    for (int y = 0; y < ch; y++) {
      final fy = (y + 0.5) / ch;
      for (int x = 0; x < cw; x++) {
        final fx = (x + 0.5) / cw;
        final sx = p[0] + ux * fx + vx * fy - 0.5;
        final sy = p[1] + uy * fx + vy * fy - 0.5;

        var x0 = sx.floor(), y0 = sy.floor();
        final ax = sx - x0, ay = sy - y0;
        var x1 = x0 + 1, y1 = y0 + 1;
        x0 = x0 < 0 ? 0 : (x0 >= iw ? iw - 1 : x0);
        x1 = x1 < 0 ? 0 : (x1 >= iw ? iw - 1 : x1);
        y0 = y0 < 0 ? 0 : (y0 >= ih ? ih - 1 : y0);
        y1 = y1 < 0 ? 0 : (y1 >= ih ? ih - 1 : y1);

        final v = lum[y0 * iw + x0] * (1 - ax) * (1 - ay) +
            lum[y0 * iw + x1] * ax * (1 - ay) +
            lum[y1 * iw + x0] * (1 - ax) * ay +
            lum[y1 * iw + x1] * ax * ay;
        final iv = v.round();
        gray[y * cw + x] = iv;
        hist[iv]++;
      }
    }

    // Percentiles 2% / 50% / 98%: contrast stretch and negative detection.
    final total = cw * ch;
    var lo = 0, hi = 255, med = 128;
    var acc = 0;
    var gotLo = false, gotMed = false, gotHi = false;
    for (int i = 0; i < 256; i++) {
      acc += hist[i];
      if (!gotLo && acc >= total * 0.02) {
        lo = i;
        gotLo = true;
      }
      if (!gotMed && acc >= total * 0.5) {
        med = i;
        gotMed = true;
      }
      if (!gotHi && acc >= total * 0.98) {
        hi = i;
        gotHi = true;
      }
    }
    final stretch = (hi - lo) > 30;
    final range = math.max(1, hi - lo);
    final invert = med < 110; // light text on a dark background

    final g = img.Image(width: cw, height: ch);
    for (int y = 0; y < ch; y++) {
      for (int x = 0; x < cw; x++) {
        var v = gray[y * cw + x];
        if (stretch) {
          v = ((v - lo) * 255 / range).round();
          v = v < 0 ? 0 : (v > 255 ? 255 : v);
        }
        if (invert) v = 255 - v;
        g.setPixelRgb(x, y, v, v, v);
      }
    }

    final ratio = cw / ch;
    final newW = math.min(math.max((height * ratio).ceil(), 16), maxWidth);
    final resized = img.copyResize(
      g,
      width: newW,
      height: height,
      interpolation:
          ch > height ? img.Interpolation.average : img.Interpolation.cubic,
    );

    // No padding here: the batch pads to the widest crop of the group.
    final rgb = imageToRgb(resized);
    final data = Float32List(height * newW);
    for (int i = 0, j = 0; i < data.length; i++, j += 3) {
      data[i] = (rgb[j] / 255.0 - 0.5) / 0.5;
    }
    return (data: data, w: newW);
  }
}