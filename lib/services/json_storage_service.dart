import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../utils/constants.dart';

class JsonStorageService {
  JsonStorageService({
    this.baseDirectory,
    this.folder = AppConstants.dataFolder,
  });

  final Directory? baseDirectory;
  final String folder;
  Directory? _dataDir;

  Future<Directory> _directory() async {
    if (_dataDir != null) return _dataDir!;
    final Directory root =
        baseDirectory ?? await getApplicationDocumentsDirectory();
    final Directory dir = Directory('${root.path}/$folder');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _dataDir = dir;
    return dir;
  }

  Future<File> _file(String fileName) async {
    final Directory dir = await _directory();
    return File('${dir.path}/$fileName');
  }

  Future<Object?> read(String fileName) async {
    try {
      final File file = await _file(fileName);
      if (!await file.exists()) return null;
      final String text = await file.readAsString();
      if (text.trim().isEmpty) return null;
      return jsonDecode(text);
    } on FormatException {
      return null;
    } on FileSystemException {
      return null;
    }
  }

  Future<void> write(String fileName, Object data) async {
    final File file = await _file(fileName);
    final File temp = File('${file.path}.tmp');
    await temp.writeAsString(jsonEncode(data), flush: true);
    await temp.rename(file.path);
  }

  Future<void> delete(String fileName) async {
    final File file = await _file(fileName);
    if (await file.exists()) await file.delete();
  }
}
