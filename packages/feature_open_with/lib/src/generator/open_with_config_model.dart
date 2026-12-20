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

    final appName = _requiredString(section, 'app_name');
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
      appId: _requiredString(section, 'app_id'),
      appName: appName,
      executable: _requiredString(section, 'executable'),
      description: _optionalString(section, 'description') ?? '',
      assets:
          (assets is YamlMap
              ? _optionalString(assets, 'folder')
              : _optionalString(section, 'assets')) ??
          'assets/open_with',
      assetsPackage: assets is YamlMap
          ? _optionalString(assets, 'package')
          : null,
      appIcon: _optionalString(section, 'app_icon'),
      linuxCategories: linux is YamlMap ? _stringList(linux, 'categories') : [],
      linuxKeywords: linux is YamlMap ? _stringList(linux, 'keywords') : [],
      windowsProgId:
          (windows is YamlMap ? _optionalString(windows, 'prog_id') : null) ??
          _pascalCase(appName),
      folders: folders is YamlMap
          ? OpenWithFoldersEntity(label: _requiredString(folders, 'label'))
          : null,
      macosInfoPlist:
          (macos is YamlMap ? _optionalString(macos, 'info_plist') : null) ??
          'macos/Runner/Info.plist',
      macosIcons:
          (macos is YamlMap ? _optionalString(macos, 'icons') : null) ??
          'macos/Runner/FileIcons',
      macosProject:
          (macos is YamlMap ? _optionalString(macos, 'project') : null) ??
          'macos/Runner.xcodeproj/project.pbxproj',
      types: [
        for (final type in types)
          if (type is YamlMap)
            OpenWithTypeEntity(
              id: _requiredString(type, 'id'),
              name: _requiredString(type, 'name'),
              extensions: [
                for (final extension in _stringList(type, 'extensions'))
                  extension.replaceFirst('.', '').toLowerCase(),
              ],
              icon: _optionalString(type, 'icon'),
              isDefault: type['default'] == true,
              progId:
                  _optionalString(type, 'prog_id') ??
                  _pascalCase(_requiredString(type, 'id')),
              mimeTypes: [
                for (final mime
                    in (type['mime_types'] as YamlList?) ?? YamlList())
                  if (mime is YamlMap)
                    MimeTypeEntity(
                      type: _requiredString(mime, 'type'),
                      comment: _optionalString(mime, 'comment'),
                      subClassOf: _optionalString(mime, 'sub_class_of'),
                      globs: _stringList(mime, 'globs'),
                      rootXml: _stringList(mime, 'root_xml'),
                    )
                  else
                    MimeTypeEntity(type: '$mime'),
              ],
            ),
      ],
    );
  }

  static String _requiredString(YamlMap map, String field) {
    final fieldValue = map[field];

    final isMissing = fieldValue == null || '$fieldValue'.isEmpty;

    if (isMissing) {
      throw OpenWithConfigException('feature_open_with: $field is missing');
    }

    return '$fieldValue';
  }

  static String? _optionalString(YamlMap map, String field) {
    final fieldValue = map[field];

    return fieldValue == null ? null : '$fieldValue';
  }

  static List<String> _stringList(YamlMap map, String field) {
    final fieldValue = map[field];

    return fieldValue is YamlList
        ? [for (final listedValue in fieldValue) '$listedValue']
        : [];
  }

  static String _pascalCase(String text) => text
      .split(RegExp('[^A-Za-z0-9]+'))
      .where((word) => word.isNotEmpty)
      .map((word) => word[0].toUpperCase() + word.substring(1))
      .join();
}
