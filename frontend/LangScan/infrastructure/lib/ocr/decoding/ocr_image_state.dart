import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'image_rgb.dart';

///Tensor - a multi-dimensional array of numbers that stores and moves 
///data through a neural network
///
///EXIF(Exchangeable Image File Format) - a standard format for storing photo metadata
///(exposure settings, location, time, orientation) often an image can be taken vertically,
///however the image data is stored horizontally, exif is the one that remembers it should be read as
///a portrait photo
///
/// The decoded image kept inside the worker isolate (static fields are
/// per isolate), so big buffers are not copied between isolates.
class OcrImageState {
  OcrImageState._();

  static img.Image? _image;
  static Uint8List? _luminance;

  //image width and height in pixels
  static int _width = 0;
  static int _height = 0;

  static Uint8List get luminance => _luminance!;
  static int get width => _width;
  static int get height => _height;


  ///method used for calculating the luminosity
  ///extracting the width and height of an image
  static void decode(Uint8List bytes) {

    //we parse the image in Bytes to an object in memory
    final decoded = img.decodeImage(bytes);
    if (decoded == null) throw Exception('Could not decode image');

    //we set the correct orientation based on exif
    final image = img.bakeOrientation(decoded);

    //set the image width and height in pixels
    final iw = image.width, ih = image.height;

    //table of color channels (rgb[j] - R, rgb[j + 1] - G, rgb[j + 2] - B
    final rgb = imageToRgb(image);

    //we calculate the luminosity of each pixel. first it's and empty table (0...255)
    final lum = Uint8List(iw * ih);
    for (var i = 0, j = 0; i < lum.length; i++, j += 3) {
      ///we calculate the luminosity based on the Rec. 709 standard (0.2126 R + 0.7152 G + 0.0722 B)
      ///the additional 5000 is used to get the nearest integer, without it the /10000
      ///would approximate it to a lower integer
      lum[i] = (2126 * rgb[j] + 7152 * rgb[j + 1] + 722 * rgb[j + 2] + 5000) ~/ 10000;
    }

    _image = image;
    _luminance = lum;
    _width = iw;
    _height = ih;
  }



  ///we fit the image data to the size of the window of the detection model
  ///[maxSide] tha max size of the longer side
  ///[maxUpscale] prevents enlarging small images excessively
  static List<Object> detectionTensor(int maxSide, double maxUpscale) {
    final image = _image!;
    final iw = _width, ih = _height;

    ///if the longest side of an image is longer than the maxSide, the image
    ///has to be scaled down.
  
    /// compute target width and height rounded to multiples of 32 for CNN downsampling.
    /// The feature map is downsampled step by step (1/1 -> 1/2 -> 1/4 -> 1/8 -> 1/16 -> 1/32),
    /// so multiples of 32 stay clean integers across every stage.
    final ratio = math.min(maxUpscale, maxSide / math.max(iw, ih));
    int nw = ((iw * ratio) / 32).round() * 32;
    int nh = ((ih * ratio) / 32).round() * 32;
    nw = math.max(nw, 32);
    nh = math.max(nh, 32);

    //if the image does not fit the text detection window then we downsize or upscale
    final resized = (nw == iw && nh == ih)
        ? image
        : img.copyResize(
            image,
            width: nw,
            height: nh,
            interpolation:
                ratio > 1 ? img.Interpolation.cubic : img.Interpolation.average,
          );


    final rgb = imageToRgb(resized);
    const mean = [0.485, 0.456, 0.406];
    const std = [0.229, 0.224, 0.225];
    final plane = nw * nh;

    //bufor tensora
    final data = Float32List(3 * plane);
    
    for (var i = 0, j = 0; i < plane; i++, j += 3) {
      ///every color channel (RGB) is normalized [0,1]
      data[i] = (rgb[j + 2] / 255.0 - mean[0]) / std[0]; // B
      data[plane + i] = (rgb[j + 1] / 255.0 - mean[1]) / std[1]; // G
      data[2 * plane + i] = (rgb[j] / 255.0 - mean[2]) / std[2]; // R
    }

    //convert to data type preferrable for transfer to an engine
    return [
      TransferableTypedData.fromList([data]), // [0] Zero-copy transferable buffer containing the CHW float32 tensor (B, G, R)
      nw,                                     // [1] Tensor width (resized width, multiple of 32)
      nh,                                     // [2] Tensor height (resized height, multiple of 32)
      iw / nw,                                // [3] scaleX: factor to map detected X coordinates back to original width
      ih / nh,                                // [4] scaleY: factor to map detected Y coordinates back to original height
      iw,                                     // [5] Original image width (after EXIF orientation)
      ih,                                     // [6] Original image height (after EXIF orientation)
    ];
  }

  static void clear() {
    _image = null;
    _luminance = null;
  }
}