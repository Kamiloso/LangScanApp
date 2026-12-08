import 'dart:convert';
import 'dart:io';

class JsonFileSaver {
  final File _file;
  JsonFileSaver(this._file);

  Future<Map<String, dynamic>?> read() async {
    if (!await _file.exists()) return null;
    try {
      final content = await _file.readAsString();
      return jsonDecode(content) as Map<String, dynamic>;
    } on FormatException {
      return null; 
    }
  }

  Future<void> write(Map<String, dynamic> json) async {
    final tmp = File('${_file.path}.tmp');
    await tmp.writeAsString(jsonEncode(json), flush: true);
    await tmp.rename(_file.path);
  }
}