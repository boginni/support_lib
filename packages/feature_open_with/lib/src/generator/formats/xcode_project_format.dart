import 'dart:convert';

import '../fnv_hash_model.dart';
import '../open_with_config_exception.dart';

/// The Runner's project.pbxproj with each `.icns` it doesn't list yet added
/// to its resources, beside Assets.xcassets, so Xcode copies it into the app.
class XcodeProjectFormat {
  const XcodeProjectFormat(
    this.project, {
    required this.iconNames,
    required this.iconsFolder,
  });

  final String project;

  /// `score.icns`, …
  final List<String> iconNames;

  /// Relative to the folder holding the Xcode project: `Runner/FileIcons`.
  final String iconsFolder;

  String get text {
    var text = project;

    for (final name in iconNames) {
      if (text.contains('/* $name */')) {
        continue;
      }

      final fileId = _objectId('file:$name');
      final buildId = _objectId('build:$name');

      text = _insertLine(
        text,
        after: '/* Begin PBXBuildFile section */\n',
        line:
            '\t\t$buildId /* $name in Resources */ = {isa = PBXBuildFile; '
            'fileRef = $fileId /* $name */; };\n',
      );
      text = _insertLine(
        text,
        after: '/* Begin PBXFileReference section */\n',
        line:
            '\t\t$fileId /* $name */ = {isa = PBXFileReference; '
            'lastKnownFileType = image.icns; name = $name; '
            'path = $iconsFolder/$name; sourceTree = "<group>"; };\n',
      );
      text = _insertLine(
        text,
        after: RegExp(r'\t\t\t\t\w{24} /\* Assets\.xcassets \*/,\n'),
        line: '\t\t\t\t$fileId /* $name */,\n',
      );
      text = _insertLine(
        text,
        after: RegExp(
          r'\t\t\t\t\w{24} /\* Assets\.xcassets in Resources \*/,\n',
        ),
        line: '\t\t\t\t$buildId /* $name in Resources */,\n',
      );
    }

    return text;
  }

  static String _insertLine(
    String text, {
    required Pattern after,
    required String line,
  }) {
    final match = after.allMatches(text).firstOrNull;

    if (match == null) {
      throw OpenWithConfigException(
        'project.pbxproj: found no place for "${line.trim()}"',
      );
    }

    return text.replaceRange(match.end, match.end, line);
  }

  /// 24 hex digits, the same for the same name, so a second run finds it.
  static String _objectId(String seed) =>
      '${FnvHashModel(utf8.encode(seed)).hex}C0FFEE00'.toUpperCase();
}
