import 'dart:typed_data';

import '../../data/this_platform.dart'
    if (dart.library.io) '../../data/io/this_platform_io.dart'
    if (dart.library.js_interop) '../../data/web/this_platform_web.dart'
    as this_platform;
import '../entities/file_stat_entity.dart';
import '../exceptions/local_file_exception.dart';

/// The file system, each failure thrown as a [LocalFileException].
///
/// Paths are as the platform writes them, so [join] uses its separator.
abstract interface class FileSystemDatasource {
  static FileSystemDatasource forThisPlatform() => this_platform.fileSystem();

  /// Whether [writeString], [copyFile] and [listFolder] work, not only reading.
  bool get isWritable;

  Future<Uint8List> readBytes(String path);

  Future<String> readString(String path);

  Future<void> writeString(String path, String text);

  bool fileExists(String path);

  bool folderExists(String path);

  /// Returns the [FileStatEntity] at [path], or null when nothing is there.
  ///
  /// QUIRK: a link to nothing counts as nothing.
  FileStatEntity? stat(String path);

  /// Creates the folder at [path], with the folders above it.
  Future<void> createFolder(String path);

  /// Returns the paths of what the folder at [path] holds.
  List<String> listFolder(String path);

  Future<void> copyFile(String sourcePath, String targetPath);

  /// Renames the file or folder at [sourcePath] to [targetPath].
  Future<void> rename(String sourcePath, String targetPath);

  Future<void> deleteFile(String path);

  /// Deletes the folder at [path], with all it holds.
  Future<void> deleteFolder(String path);

  Future<void> setLastModified(String path, DateTime time);

  String parentOf(String path);

  String absolute(String path);

  String join(String folder, String name);
}
