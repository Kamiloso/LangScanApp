import 'dart:typed_data';
import 'package:image/image.dart' as img;

// RGB (3 bytes per pixel). Fast path first, slower per-pixel fallback
// when the image format is unusual.
Uint8List imageToRgb(img.Image im) {
  final n = im.width * im.height;
  final fast = im.getBytes(order: img.ChannelOrder.rgb);

  //if all colors have just three bytes per pixel (RGB) the we are done
  if (fast.length == n * 3) return fast;

  final out = Uint8List(n * 3);
  var k = 0;
  for (var y = 0; y < im.height; y++) {
    for (var x = 0; x < im.width; x++) {
      final px = im.getPixel(x, y);
      out[k++] = px.r.toInt().clamp(0, 255);
      out[k++] = px.g.toInt().clamp(0, 255);
      out[k++] = px.b.toInt().clamp(0, 255);
    }
  }
  return out;
}