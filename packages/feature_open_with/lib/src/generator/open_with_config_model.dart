import 'package:yaml/yaml.dart';

import 'entities/mime_type_entity.dart';
import 'entities/open_with_config_entity.dart';
import 'entities/open_with_folders_entity.dart';
import 'entities/open_with_type_entity.dart';
import 'open_with_config_exception.dart';

/// The `feature_open_with:` section of an app's pubspec.yaml (the README
/// shows every key).
class OpenWithConfigModel {
  const OpenWithConfigModel(this.pubspec);

  final String pubspec;

  OpenWithConfigEntity get entity {
    final root = loadYaml(pubspec);
    final section = root is YamlMap ? root['feature_open_with'] : null;

    if (section is! YamlMap) {
      throw const OpenWithConfigException(
        'pubspec.yaml has no feature_open_with: section',
      );
    }

    final appName = _string(section, 'app_name');
    final linux = section['linux'];
    final windows = section['windows'];
    final macos = section['macos'];
    final folders = section['folders'];
    final assets = section['assets'];
    final types = section['types'];

    if (types is! YamlList || types.isEmpty) {
      throw const OpenWithConfigException(
        'feature_open_with: needs a list of types',
      );
    }

    return OpenWithConfigEntity(
      appId: _string(section, 'app_id'),
      appName: appName,
      executable: _string(section, 'executable'),
      description: _optional(section, 'description') ?? '',
      assets:
          (assets is YamlMap
              ? _optional(assets, 'folder')
              : _optional(section, 'assets')) ??
          'assets/open_with',
      assetsPackage: assets is YamlMap ? _optional(assets, 'package') : null,
      appIcon: _optional(section, 'app_icon'),
      linuxCategories: linux is YamlMap ? _strings(linux, 'categories') : [],
      linuxKeywords: linux is YamlMap ? _strings(linux, 'keywords') : [],
      windowsProgId:
          (windows is YamlMap ? _optional(windows, 'prog_id') : null) ??
          _pascalCase(appName),
      folders: folders is YamlMap
          ? OpenWithFoldersEntity(label: _string(folders, 'label'))
          : null,
      macosInfoPlist:
          (macos is YamlMap ? _optional(macos, 'info_plist') : null) ??
          'macos/Runner/Info.plist',
      macosIcons:
          (macos is YamlMap ? _optional(macos, 'icons') : null) ??
          'macos/Runner/FileIcons',
      macosProject:
          (macos is YamlMap ? _optional(macos, 'project') : null) ??
          'macos/Runner.xcodeproj/project.pbxproj',
      types: [
        for (final type in types)
          if (type is YamlMap)
            OpenWithTypeEntity(
              id: _string(type, 'id'),
              name: _string(type, 'name'),
              extensions: [
                for (final extension in _strings(type, 'extensions'))
                  extension.replaceFirst('.', '').toLowerCase(),
              ],
              icon: _optional(type, 'icon'),
              isDefault: type['default'] == true,
              progId:
                  _optional(type, 'prog_id') ??
                  _pascalCase(_string(type, 'id')),
              mimeTypes: [
                for (final mime
                    in (type['mime_types'] as YamlList?) ?? YamlList())
                  if (mime is YamlMap)
                    MimeTypeEntity(
                      type: _string(mime, 'type'),
                      comment: _optional(mime, 'comment'),
                      subClassOf: _optional(mime, 'sub_class_of'),
                      globs: _strings(mime, 'globs'),
                      rootXml: _strings(mime, 'root_xml'),
                    )
                  else
                    MimeTypeEntity(type: '$mime'),
              ],
            ),
      ],
    );
  }

  static String _string(YamlMap map, String key) {
    final value = map[key];

    if (value == null || '$value'.isEmpty) {
      throw OpenWithConfigException('feature_open_with: $key is missing');
    }

    return '$value';
  }

  static String? _optional(YamlMap map, String key) {
    final value = map[key];

    return value == null ? null : '$value';
  }

  static List<String> _strings(YamlMap map, String key) {
    final value = map[key];

    return value is YamlList ? [for (final item in value) '$item'] : [];
  }

  static String _pascalCase(String text) => text
      .split(RegExp('[^A-Za-z0-9]+'))
      .where((word) => word.isNotEmpty)
      .map((word) => word[0].toUpperCase() + word.substring(1))
      .join();
}
