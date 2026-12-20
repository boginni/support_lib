import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import '../../domain/contracts/file_system_datasource.dart';
import '../../domain/entities/file_stat_entity.dart';
import '../../domain/exceptions/local_file_exception.dart';
import '../unsupported/path_text_model.dart';

const _readOnlyMessage = 'A browser can only read files';

/// A [FileSystemDatasource] that reads URLs, as a browser has no files.
///
/// QUIRK: a file picked is a `blob:` URL, gone when the page reloads; an
/// asset or a download is `http(s):`. They are read, never written. A URL is
/// said to exist once it has been read in this page, as a browser can't tell
/// without fetching it.
class WebFileSystemDatasource implements FileSystemDatasource {
  WebFileSystemDatasource({required this.readPaths});

  /// The URLs [readBytes] has read in this page, so [fileExists] knows them.
  final Set<String> readPaths;

  @override
  bool get isWritable => false;

  @override
  Future<Uint8List> readBytes(String path) async {
    final web.Response response;

    try {
      response = await web.window.fetch(path.toJS).toDart;
    } catch (e) {
      throw LocalFileException('$e', path: path);
    }

    if (response.ok == false) {
      throw LocalFileException(
        'The browser answered ${response.status}',
        path: path,
      );
    }

    final buffer = await response.arrayBuffer().toDart;

    readPaths.add(path);

    return buffer.toDart.asUint8List();
  }

  @override
  Future<String> readString(String path) async =>
      utf8.decode(await readBytes(path), allowMalformed: true);

  @override
  Future<void> writeString(String path, String text) async =>
      throw LocalFileException(_readOnlyMessage, path: path);

  @override
  bool fileExists(String path) => readPaths.contains(path);

  @override
  bool folderExists(String path) => false;

  @override
  FileStatEntity? stat(String path) => null;

  @override
  Future<void> createFolder(String path) async =>
      throw LocalFileException(_readOnlyMessage, path: path);

  @override
  List<String> listFolder(String path) =>
      throw LocalFileException(_readOnlyMessage, path: path);

  @override
  Future<void> copyFile(String sourcePath, String targetPath) async =>
      throw LocalFileException(_readOnlyMessage, path: sourcePath);

  @override
  Future<void> rename(String sourcePath, String targetPath) async =>
      throw LocalFileException(_readOnlyMessage, path: sourcePath);

  @override
  Future<void> deleteFile(String path) async =>
      throw LocalFileException(_readOnlyMessage, path: path);

  @override
  Future<void> deleteFolder(String path) async =>
      throw LocalFileException(_readOnlyMessage, path: path);

  @override
  Future<void> setLastModified(String path, DateTime time) async =>
      throw LocalFileException(_readOnlyMessage, path: path);

  @override
  String parentOf(String path) => PathTextModel(path).parent;

  @override
  String absolute(String path) => path;

  @override
  String join(String folder, String name) => PathTextModel(folder).joined(name);
}
