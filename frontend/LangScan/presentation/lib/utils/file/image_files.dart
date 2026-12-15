import 'package:file_picker/file_picker.dart';

class ImageFiles {
  ImageFiles._();

  static const List<String> supportedExtensions = [
    'jpg', 'jpeg', 'png', 'bmp', 'gif', 'webp', 'tif', 'tiff', //
  ];

  static bool isSupported(String path) {
    final dot = path.lastIndexOf('.');
    if (dot < 0) return false;
    return supportedExtensions.contains(path.substring(dot + 1).toLowerCase());
  }

  /// For dropped files (the picker already filters by type).
  static List<String> onlyImages(Iterable<String> paths) =>
      paths.where(isSupported).toList();

  /// System picker: explorer on desktop, gallery / files on Android.
  static Future<List<String>> pick() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
    );
    if (result == null) return const [];
    return result.files.map((f) => f.path).whereType<String>().toList();
  }
}