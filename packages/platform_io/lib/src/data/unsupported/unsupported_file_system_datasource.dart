import 'dart:typed_data';

import '../../domain/contracts/file_system_datasource.dart';
import '../../domain/entities/file_stat_entity.dart';
import '../../domain/exceptions/local_file_exception.dart';
import 'path_text_model.dart';

const _unsupportedMessage = 'Files are not available on this platform';

/// A [FileSystemDatasource] where nothing is there and nothing can be written.
class UnsupportedFileSystemDatasource implements FileSystemDatasource {
  const UnsupportedFileSystemDatasource();

  @override
  bool get isWritable => false;

  @override
  Future<Uint8List> readBytes(String path) async =>
      throw LocalFileException(_unsupportedMessage, path: path);

  @override
  Future<String> readString(String path) async =>
      throw LocalFileException(_unsupportedMessage, path: path);

  @override
  Future<void> writeString(String path, String text) async =>
      throw LocalFileException(_unsupportedMessage, path: path);

  @override
  bool fileExists(String path) => false;

  @override
  bool folderExists(String path) => false;

  @override
  FileStatEntity? stat(String path) => null;

  @override
  Future<void> createFolder(String path) async =>
      throw LocalFileException(_unsupportedMessage, path: path);

  @override
  List<String> listFolder(String path) =>
      throw LocalFileException(_unsupportedMessage, path: path);

  @override
  Future<void> copyFile(String sourcePath, String targetPath) async =>
      throw LocalFileException(_unsupportedMessage, path: sourcePath);

  @override
  Future<void> rename(String sourcePath, String targetPath) async =>
      throw LocalFileException(_unsupportedMessage, path: sourcePath);

  @override
  Future<void> deleteFile(String path) async =>
      throw LocalFileException(_unsupportedMessage, path: path);

  @override
  Future<void> deleteFolder(String path) async =>
      throw LocalFileException(_unsupportedMessage, path: path);

  @override
  Future<void> setLastModified(String path, DateTime time) async =>
      throw LocalFileException(_unsupportedMessage, path: path);

  @override
  String parentOf(String path) => PathTextModel(path).parent;

  @override
  String absolute(String path) => path;

  @override
  String join(String folder, String name) => PathTextModel(folder).joined(name);
}
