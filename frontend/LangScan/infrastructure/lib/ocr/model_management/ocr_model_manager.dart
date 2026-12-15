import 'dart:io';
import 'dart:typed_data';
import 'package:path/path.dart' as p;

typedef AssetLoader = Future<ByteData> Function(String assetPath);
typedef DirectoryProvider = Future<Directory> Function();

// ONNX Runtime expects a real file path on disk rather than reading directly
// from an in-memory application asset (RAM).
class OcrModelManager {
  OcrModelManager._();

  static Future<String> modelPath(
    String assetPath, {
    required AssetLoader loadAsset,
    required DirectoryProvider getSupportDirectory,
  }) async {

    //the support directorry for app's files
    final dir = await getSupportDirectory();
    final file = File(p.join(dir.path, p.basename(assetPath)));

    //load the asset
    final data = await loadAsset(assetPath);

    //create the file
    if (!await file.exists() || await file.length() != data.lengthInBytes) {
      await file.create(recursive: true);
      await file.writeAsBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        flush: true,
      );
    }
    return file.path;
  }
}