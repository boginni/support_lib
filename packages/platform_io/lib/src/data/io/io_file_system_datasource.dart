import 'dart:io';
import 'dart:typed_data';

import '../../domain/contracts/file_system_datasource.dart';
import '../../domain/entities/file_kind_enum.dart';
import '../../domain/entities/file_stat_entity.dart';
import '../../domain/exceptions/local_file_exception.dart';

class IoFileSystemDatasource implements FileSystemDatasource {
  const IoFileSystemDatasource();

  @override
  bool get isWritable => true;

  @override
  Future<Uint8List> readBytes(String path) =>
      _guardFileSystem(path, () => File(path).readAsBytes());

  @override
  Future<String> readString(String path) =>
      _guardFileSystem(path, () => File(path).readAsString());

  @override
  Future<void> writeString(String path, String text) =>
      _guardFileSystem(path, () => File(path).writeAsString(text));

  @override
  bool fileExists(String path) => File(path).existsSync();

  @override
  bool folderExists(String path) => Directory(path).existsSync();

  @override
  FileStatEntity? stat(String path) {
    final fileStat = FileStat.statSync(path);

    final kind = switch (fileStat.type) {
      FileSystemEntityType.file => FileKindEnum.file,
      FileSystemEntityType.directory => FileKindEnum.folder,
      FileSystemEntityType.link => FileKindEnum.link,
      FileSystemEntityType.notFound => null,
      _ => FileKindEnum.other,
    };

    return kind == null
        ? null
        : FileStatEntity(
            kind: kind,
            size: fileStat.size,
            modified: fileStat.modified,
          );
  }

  @override
  Future<void> createFolder(String path) =>
      _guardFileSystem(path, () => Directory(path).create(recursive: true));

  @override
  List<String> listFolder(String path) {
    try {
      return [for (final entity in Directory(path).listSync()) entity.path];
    } on FileSystemException catch (e) {
      throw LocalFileException(e.message, path: e.path ?? path);
    }
  }

  @override
  Future<void> copyFile(String sourcePath, String targetPath) =>
      _guardFileSystem(sourcePath, () => File(sourcePath).copy(targetPath));

  @override
  Future<void> rename(String sourcePath, String targetPath) => _guardFileSystem(
    sourcePath,
    () => FileSystemEntity.isDirectorySync(sourcePath)
        ? Directory(sourcePath).rename(targetPath)
        : File(sourcePath).rename(targetPath),
  );

  @override
  Future<void> deleteFile(String path) =>
      _guardFileSystem(path, () => File(path).delete());

  @override
  Future<void> deleteFolder(String path) =>
      _guardFileSystem(path, () => Directory(path).delete(recursive: true));

  @override
  Future<void> setLastModified(String path, DateTime time) =>
      _guardFileSystem(path, () => File(path).setLastModified(time));

  @override
  String parentOf(String path) => File(path).parent.path;

  @override
  String absolute(String path) => File(path).absolute.path;

  @override
  String join(String folder, String name) =>
      '$folder${Platform.pathSeparator}$name';

  static Future<T> _guardFileSystem<T>(
    String path,
    Future<T> Function() work,
  ) async {
    try {
      return await work();
    } on FileSystemException catch (e) {
      throw LocalFileException(e.message, path: e.path ?? path);
    }
  }
}
