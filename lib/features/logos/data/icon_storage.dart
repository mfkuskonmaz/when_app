import 'dart:io';
import 'dart:typed_data';

/// Abonelik görsellerini `<docs>/icons/` altında saklar.
class IconStorage {
  IconStorage(this._baseDir);

  final Future<Directory> Function() _baseDir;

  Future<String> saveBytes(
    int subId,
    Uint8List bytes, {
    required String ext,
  }) async {
    final file = await _newFile(subId, ext);
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<String> copyFile(int subId, String sourcePath) async {
    final dot = sourcePath.lastIndexOf('.');
    final sep = sourcePath.lastIndexOf(RegExp(r'[/\\]'));
    final ext = dot > sep ? sourcePath.substring(dot + 1) : '';
    final file = await _newFile(subId, ext.isEmpty ? 'png' : ext);
    await File(sourcePath).copy(file.path);
    return file.path;
  }

  Future<void> delete(String? path) async {
    if (path == null) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }

  Future<File> _newFile(int subId, String ext) async {
    final dir = Directory('${(await _baseDir()).path}/icons');
    await dir.create(recursive: true);
    final stamp = DateTime.now().microsecondsSinceEpoch;
    return File('${dir.path}/sub_${subId}_$stamp.$ext');
  }
}
