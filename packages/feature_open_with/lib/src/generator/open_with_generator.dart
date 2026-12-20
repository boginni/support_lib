// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:yaml/yaml.dart';

import 'entities/open_with_config_entity.dart';
import 'fnv_hash_model.dart';
import 'formats/icns_format.dart';
import 'formats/ico_format.dart';
import 'formats/icon_sizes_format.dart';
import 'formats/info_plist_format.dart';
import 'formats/linux_script_format.dart';
import 'formats/mime_info_format.dart';
import 'formats/pubspec_assets_format.dart';
import 'formats/windows_script_format.dart';
import 'formats/xcode_project_format.dart';
import 'open_with_config_exception.dart';
import 'open_with_config_model.dart';

/// Writes, from the project's pubspec.yaml:
/// - the bundled assets folder, in the app or its assets package (emptied
///   first: it holds nothing else): `manifest.json`, `open_with_linux.sh`,
///   `open_with_windows.ps1`, `mime.xml`, `app_icon.png`, and a folder per
///   type with an icon, `<type>/<size>.png` and `<type>/icon.ico`, all listed
///   under that pubspec's `flutter: assets:`;
/// - on macOS, when the project has it: `<type>.icns`, the Info.plist's
///   document types and the Xcode project's resources.
class OpenWithGenerator {
  const OpenWithGenerator(this.root);

  final Directory root;

  static const linuxIconSizes = [16, 22, 24, 32, 48, 64, 128, 256, 512];

  void run() {
    final pubspec = File(_rootPath('pubspec.yaml')).readAsStringSync();
    final config = OpenWithConfigModel(pubspec).entity;
    final icons = {
      for (final type in config.typesWithIcons)
        type.id: IconSizesFormat(
          _readBytes(type.icon!),
          name: type.icon!,
        ).sized({...linuxIconSizes, ...IcoFormat.sizes, ...IcnsFormat.sizes}),
    };

    final appIcon = config.appIcon == null
        ? null
        : IconSizesFormat(
            _readBytes(config.appIcon!),
            name: config.appIcon!,
          ).sized([256])[256]!;
    final mimeInfo = MimeInfoFormat(config).text;
    final stamp = FnvHashModel([
      ...utf8.encode(_linuxScript(config, '', mimeInfo)),
      ...utf8.encode(WindowsScriptFormat(config, stamp: '').text),
      ...utf8.encode(mimeInfo ?? ''),
      for (final sizes in icons.values) ...sizes[256]!,
      ...?appIcon,
    ]).hex;

    final owner = _assetsOwner(pubspec, config);

    _writeAssets(config, owner, icons, appIcon, mimeInfo, stamp);
    _listAssets(config, owner, icons.keys);
    _writeMacos(config, icons);
    print(
      'The app finds them at ${config.bundledAssets} '
      '(ScriptOpenWithRegistration.assetsFolder).',
    );
  }

  /// The project folder, relative to [root], holding the bundled part: the
  /// assets package's path dependency, or the app.
  String _assetsOwner(String pubspec, OpenWithConfigEntity config) {
    final package = config.assetsPackage;

    if (package == null) {
      return '.';
    }

    final dependencies = (loadYaml(pubspec) as YamlMap)['dependencies'];
    final dependency = dependencies is YamlMap ? dependencies[package] : null;
    final path = dependency is YamlMap ? dependency['path'] : null;

    if (path == null) {
      throw OpenWithConfigException(
        'feature_open_with: assets: package $package is not a path '
        'dependency of the app',
      );
    }

    return '$path';
  }

  void _listAssets(
    OpenWithConfigEntity config,
    String owner,
    Iterable<String> typeFolders,
  ) {
    final pubspec = File(_rootPath('$owner/pubspec.yaml'));
    final listed = PubspecAssetsFormat(
      pubspec.readAsStringSync(),
      root: config.assets,
      folders: [
        config.assets,
        for (final id in typeFolders) '${config.assets}/$id',
      ],
    ).text;

    if (listed != pubspec.readAsStringSync()) {
      pubspec.writeAsStringSync(listed);
      print('Listed ${config.assets}/ in $owner/pubspec.yaml');
    }
  }

  void _writeAssets(
    OpenWithConfigEntity config,
    String owner,
    Map<String, Map<int, Uint8List>> icons,
    Uint8List? appIcon,
    String? mimeInfo,
    String stamp,
  ) {
    final folder = Directory(_rootPath('$owner/${config.assets}'));

    if (folder.existsSync()) {
      folder.deleteSync(recursive: true);
    }

    folder.createSync(recursive: true);

    void write(String name, Object content) {
      final file = File('${folder.path}/$name')
        ..parent.createSync(recursive: true);

      if (content is String) {
        file.writeAsStringSync(content);
      } else {
        file.writeAsBytesSync(content as List<int>);
      }
    }

    write(
      'manifest.json',
      '${const JsonEncoder.withIndent('  ').convert({'app_id': config.appId, 'stamp': stamp})}\n',
    );
    write('open_with_linux.sh', _linuxScript(config, stamp, mimeInfo));
    write(
      'open_with_windows.ps1',
      WindowsScriptFormat(config, stamp: stamp).text,
    );

    if (!Platform.isWindows) {
      Process.runSync('chmod', ['+x', '${folder.path}/open_with_linux.sh']);
    }

    if (mimeInfo != null) {
      write('mime.xml', mimeInfo);
    }

    if (appIcon != null) {
      write('app_icon.png', appIcon);
    }

    for (final MapEntry(key: id, value: sizes) in icons.entries) {
      for (final size in linuxIconSizes) {
        write('$id/$size.png', sizes[size]!);
      }

      write(
        '$id/icon.ico',
        IcoFormat({
          for (final size in IcoFormat.sizes) size: sizes[size]!,
        }).bytes,
      );
    }

    print('Wrote $owner/${config.assets}/');
  }

  void _writeMacos(
    OpenWithConfigEntity config,
    Map<String, Map<int, Uint8List>> icons,
  ) {
    final plist = File(_rootPath(config.macosInfoPlist));

    if (!plist.existsSync()) {
      return;
    }

    final iconsFolder = Directory(_rootPath(config.macosIcons))
      ..createSync(recursive: true);

    for (final MapEntry(key: id, value: sizes) in icons.entries) {
      File('${iconsFolder.path}/$id.icns').writeAsBytesSync(
        IcnsFormat({
          for (final size in IcnsFormat.sizes) size: sizes[size]!,
        }).bytes,
      );
    }

    plist.writeAsStringSync(
      InfoPlistFormat(config, plist.readAsStringSync()).text,
    );

    final project = File(_rootPath(config.macosProject));

    if (project.existsSync()) {
      final projectFolder = project.parent.parent.path;
      final relativeIcons =
          iconsFolder.absolute.path.startsWith(
            '${Directory(projectFolder).absolute.path}/',
          )
          ? iconsFolder.absolute.path.substring(
              Directory(projectFolder).absolute.path.length + 1,
            )
          : throw OpenWithConfigException(
              '${config.macosIcons} is not inside $projectFolder',
            );

      project.writeAsStringSync(
        XcodeProjectFormat(
          project.readAsStringSync(),
          iconNames: [for (final id in icons.keys) '$id.icns'],
          iconsFolder: relativeIcons,
        ).text,
      );
    }

    print('Wrote ${config.macosInfoPlist} and ${config.macosIcons}/');
  }

  String _linuxScript(
    OpenWithConfigEntity config,
    String stamp,
    String? mimeInfo,
  ) => LinuxScriptFormat(
    config,
    stamp: stamp,
    iconSizes: linuxIconSizes,
    hasMimeInfo: mimeInfo != null,
  ).text;

  Uint8List _readBytes(String relative) {
    final file = File(_rootPath(relative));

    if (!file.existsSync()) {
      throw OpenWithConfigException('$relative not found');
    }

    return file.readAsBytesSync();
  }

  String _rootPath(String relative) => '${root.path}/$relative';
}
