import 'package:path/path.dart' as p;
import 'package:platform_io/platform_io.dart';

import '../domain/contracts/file_browser_source.dart';
import '../domain/entities/file_entry_entity.dart';
import '../domain/entities/file_place_entity.dart';
import '../domain/entities/file_place_kind_enum.dart';
import 'xdg_user_dirs_format.dart';

class LocalFileBrowserSource implements FileBrowserSource {
  const LocalFileBrowserSource({this.files, this.host, this.background});

  /// The [files], [host] and [background] to use, each null for this platform's.
  final FileSystemDatasource? files;
  final HostPlatformDatasource? host;
  final BackgroundWorkDatasource? background;

  FileSystemDatasource get _disk =>
      files ?? FileSystemDatasource.forThisPlatform();

  HostPlatformDatasource get _platform =>
      host ?? HostPlatformDatasource.forThisPlatform();

  BackgroundWorkDatasource get _worker =>
      background ?? BackgroundWorkDatasource.forThisPlatform();

  @override
  Future<List<FilePlaceEntity>> places() {
    final disk = _disk;
    final platform = _platform.platform;
    final environment = _platform.environment;

    return _worker.run(() => _findPlaces(disk, platform, environment));
  }

  @override
  Future<List<FileEntryEntity>> list(String folder) {
    final disk = _disk;

    return _worker.run(() => _listEntries(disk, folder));
  }

  @override
  Future<bool> folderExists(String path) async => _disk.folderExists(path);

  @override
  Future<bool> exists(String path) async => _disk.stat(path) != null;

  @override
  Future<String> createFolder(String parent, String name) async {
    final path = p.join(parent, name);

    if (await exists(path)) {
      throw LocalFileException('Already exists', path: path);
    }

    await _disk.createFolder(path);

    return path;
  }

  static List<FileEntryEntity> _listEntries(
    FileSystemDatasource disk,
    String folder,
  ) {
    final entries = <FileEntryEntity>[];

    for (final entryPath in disk.listFolder(folder)) {
      final stat = disk.stat(entryPath);

      if (stat == null) {
        continue;
      }

      entries.add(
        FileEntryEntity(
          path: entryPath,
          name: p.basename(entryPath),
          isFolder: stat.kind == FileKindEnum.folder,
          size: stat.size,
          modified: stat.modified,
        ),
      );
    }

    return entries;
  }

  static Future<List<FilePlaceEntity>> _findPlaces(
    FileSystemDatasource disk,
    HostPlatformEnum platform,
    Map<String, String> environment,
  ) async {
    final home = environment['HOME'] ?? environment['USERPROFILE'];
    final places = <FilePlaceEntity>[];

    if (home != null) {
      final config = p.join(
        environment['XDG_CONFIG_HOME'] ?? p.join(home, '.config'),
        'user-dirs.dirs',
      );
      final named = disk.fileExists(config)
          ? const XdgUserDirsFormat().parse(
              await disk.readString(config),
              home: home,
            )
          : const <FilePlaceKindEnum, String>{};
      const usual = {
        FilePlaceKindEnum.desktop: 'Desktop',
        FilePlaceKindEnum.documents: 'Documents',
        FilePlaceKindEnum.downloads: 'Downloads',
        FilePlaceKindEnum.music: 'Music',
        FilePlaceKindEnum.pictures: 'Pictures',
      };

      places
        ..add(FilePlaceEntity(path: home, kind: FilePlaceKindEnum.home))
        ..addAll([
          for (final usualFolder in usual.entries)
            FilePlaceEntity(
              path: named[usualFolder.key] ?? p.join(home, usualFolder.value),
              kind: usualFolder.key,
            ),

          FilePlaceEntity(
            path:
                named[FilePlaceKindEnum.videos] ??
                p.join(
                  home,
                  platform == HostPlatformEnum.macos ? 'Movies' : 'Videos',
                ),
            kind: FilePlaceKindEnum.videos,
          ),
        ]);
    }

    places.addAll([
      for (final path in _deviceFolders(disk, platform, environment['USER']))
        FilePlaceEntity(path: path, kind: FilePlaceKindEnum.device),
    ]);
    final existingPlaces = places.where(
      (place) => disk.folderExists(place.path),
    );
    final seenPaths = <String>{};

    return existingPlaces.where((place) => seenPaths.add(place.path)).toList();
  }

  static List<String> _deviceFolders(
    FileSystemDatasource disk,
    HostPlatformEnum platform,
    String? user,
  ) {
    if (platform == HostPlatformEnum.windows) {
      return [
        for (var letterCode = 65; letterCode <= 90; letterCode++)
          '${String.fromCharCode(letterCode)}:\\',
      ];
    }

    final mounts = platform == HostPlatformEnum.macos
        ? ['/Volumes']
        : [
            if (user != null) ...['/run/media/$user', '/media/$user'],
          ];

    return ['/', for (final mount in mounts) ..._foldersIn(disk, mount)];
  }

  static List<String> _foldersIn(FileSystemDatasource disk, String folder) {
    try {
      return disk
          .listFolder(folder)
          .where(
            (entryPath) => disk.stat(entryPath)?.kind == FileKindEnum.folder,
          )
          .toList();
    } on LocalFileException {
      return const [];
    }
  }
}
