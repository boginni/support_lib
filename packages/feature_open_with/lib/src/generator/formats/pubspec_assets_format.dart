import '../open_with_config_exception.dart';

/// A pubspec.yaml with [folders] listed under `flutter: assets:`, in place
/// of every entry inside [root] it listed before (a type removed takes its
/// folder away), the rest of the file as it was. Flutter's asset folders
/// aren't recursive: each type's folder is an entry of its own.
class PubspecAssetsFormat {
  const PubspecAssetsFormat(
    this.pubspec, {
    required this.root,
    required this.folders,
  });

  final String pubspec;

  /// The bundled part's folder, which every one of [folders] is inside.
  final String root;
  final List<String> folders;

  String get text {
    final lines = pubspec.split('\n');
    final flutterLine = lines.indexWhere(
      (line) => line.trimRight() == 'flutter:',
    );
    final flutterEnd = flutterLine < 0
        ? -1
        : lines.indexWhere(
            (line) => RegExp(r'^[^\s#]').hasMatch(line),
            flutterLine + 1,
          );
    final assetsLine = flutterLine < 0
        ? -1
        : lines.indexWhere(
            (line) => RegExp(r'^\s+assets:\s*$').hasMatch(line),
            flutterLine,
          );

    if (assetsLine < 0 || (flutterEnd >= 0 && assetsLine > flutterEnd)) {
      throw const OpenWithConfigException(
        'The pubspec.yaml holding the assets needs a flutter: assets: list',
      );
    }

    final assetsIndent = _indentOf(lines[assetsLine]);
    var listEnd = assetsLine + 1;
    String? itemIndent;
    int? firstManaged;
    final kept = <String>[];
    final prefix = root.endsWith('/') ? root : '$root/';

    while (listEnd < lines.length) {
      final line = lines[listEnd];
      final trimmed = line.trim();

      if (trimmed.isNotEmpty &&
          !trimmed.startsWith('#') &&
          _indentOf(line) <= assetsIndent &&
          !trimmed.startsWith('- ')) {
        break;
      }

      final entry = RegExp(r'^(\s*)- (.+?)\s*$').firstMatch(line);

      if (entry != null) {
        itemIndent ??= entry.group(1);

        if ('${entry.group(2)}/'.startsWith(prefix)) {
          firstManaged ??= kept.length;
          listEnd++;
          continue;
        }
      }

      kept.add(line);
      listEnd++;
    }

    while (kept.isNotEmpty && kept.last.trim().isEmpty) {
      kept.removeLast();
    }

    final indent = itemIndent ?? '${' ' * assetsIndent}  ';
    final entries = [
      for (final folder in folders)
        '$indent- ${folder.endsWith('/') ? folder : '$folder/'}',
    ];
    final at = firstManaged ?? kept.length;
    final list = [...kept.take(at), ...entries, ...kept.skip(at)];
    final trailing = lines
        .skip(assetsLine + 1)
        .take(listEnd - assetsLine - 1)
        .toList()
        .reversed
        .takeWhile((line) => line.trim().isEmpty)
        .length;

    return [
      ...lines.take(assetsLine + 1),
      ...list,
      for (var index = 0; index < trailing; index++) '',
      ...lines.skip(listEnd),
    ].join('\n');
  }

  static int _indentOf(String line) => line.length - line.trimLeft().length;
}
