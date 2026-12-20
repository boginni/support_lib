import '../entities/open_with_config_entity.dart';
import '../open_with_config_exception.dart';

/// The app's Info.plist with its `CFBundleDocumentTypes` written from the
/// config, in place of the ones there, or before `CFBundleExecutable`.
class InfoPlistFormat {
  const InfoPlistFormat(this.config, this.plist);

  final OpenWithConfigEntity config;
  final String plist;

  String get text {
    const key = '\t<key>CFBundleDocumentTypes</key>\n';
    final start = plist.indexOf(key);

    if (start < 0) {
      final anchor = plist.indexOf('\t<key>CFBundleExecutable</key>');

      if (anchor < 0) {
        throw const OpenWithConfigException(
          'Info.plist has no CFBundleExecutable to put the types before',
        );
      }

      return plist.replaceRange(anchor, anchor, '$key$_documentTypes');
    }

    final arrayStart = plist.indexOf('<array>', start);
    var depth = 0;
    var index = arrayStart;

    while (index < plist.length) {
      final open = plist.indexOf('<array>', index);
      final close = plist.indexOf('</array>', index);

      if (close < 0) {
        break;
      }

      if (open >= 0 && open < close) {
        depth++;
        index = open + '<array>'.length;
        continue;
      }

      depth--;
      index = close + '</array>'.length;

      if (depth == 0) {
        final lineEnd = plist.indexOf('\n', index);

        return plist.replaceRange(
          start,
          lineEnd < 0 ? plist.length : lineEnd + 1,
          '$key$_documentTypes',
        );
      }
    }

    throw const OpenWithConfigException(
      'Info.plist: CFBundleDocumentTypes array is not closed',
    );
  }

  String get _documentTypes {
    final buffer = StringBuffer('\t<array>\n');

    for (final type in config.types) {
      buffer
        ..writeln('\t\t<dict>')
        ..writeln('\t\t\t<key>CFBundleTypeName</key>')
        ..writeln('\t\t\t<string>${_escapedXml(type.name)}</string>')
        ..writeln('\t\t\t<key>CFBundleTypeRole</key>')
        ..writeln('\t\t\t<string>Viewer</string>')
        ..writeln('\t\t\t<key>LSHandlerRank</key>')
        ..writeln(
          '\t\t\t<string>${type.isDefault ? 'Owner' : 'Alternate'}</string>',
        );

      if (type.icon != null) {
        buffer
          ..writeln('\t\t\t<key>CFBundleTypeIconFile</key>')
          ..writeln('\t\t\t<string>${type.id}</string>');
      }

      buffer
        ..writeln('\t\t\t<key>CFBundleTypeExtensions</key>')
        ..writeln('\t\t\t<array>');

      for (final extension in type.extensions) {
        buffer.writeln('\t\t\t\t<string>$extension</string>');
      }

      buffer
        ..writeln('\t\t\t</array>')
        ..writeln('\t\t</dict>');
    }

    final folders = config.folders;

    if (folders != null) {
      buffer
        ..writeln('\t\t<dict>')
        ..writeln('\t\t\t<key>CFBundleTypeName</key>')
        ..writeln('\t\t\t<string>${_escapedXml(folders.label)}</string>')
        ..writeln('\t\t\t<key>CFBundleTypeRole</key>')
        ..writeln('\t\t\t<string>Viewer</string>')
        ..writeln('\t\t\t<key>LSHandlerRank</key>')
        ..writeln('\t\t\t<string>Alternate</string>')
        ..writeln('\t\t\t<key>LSItemContentTypes</key>')
        ..writeln('\t\t\t<array>')
        ..writeln('\t\t\t\t<string>public.folder</string>')
        ..writeln('\t\t\t</array>')
        ..writeln('\t\t</dict>');
    }

    buffer.writeln('\t</array>');

    return buffer.toString();
  }

  static String _escapedXml(String text) => text
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');
}
