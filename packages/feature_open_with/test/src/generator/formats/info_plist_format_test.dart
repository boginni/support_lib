import 'package:feature_open_with/src/generator/formats/info_plist_format.dart';
import 'package:feature_open_with/src/generator/open_with_config_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../open_with_config_fixture.dart';

void main() {
  final config = const OpenWithConfigModel(openWithPubspec).entity;
  const head = '<plist version="1.0">\n<dict>\n';
  const tail =
      '\t<key>CFBundleExecutable</key>\n\t<string>x</string>\n</dict>\n</plist>\n';

  test('given an Info.plist without document types '
      'when they are written '
      'then they go before CFBundleExecutable, the folder one included', () {
    final text = InfoPlistFormat(config, '$head$tail').text;

    expect(text, startsWith('$head\t<key>CFBundleDocumentTypes</key>\n'));
    expect(text, endsWith(tail));
    expect(text, contains('<string>Owner</string>'));
    expect(text, contains('<string>board</string>'));
    expect(text, contains('<string>public.folder</string>'));
  });

  test('given document types already there, with nested arrays '
      'when they are written again '
      'then they are replaced, the rest kept', () {
    final first = InfoPlistFormat(config, '$head$tail').text;
    const old =
        '$head\t<key>CFBundleDocumentTypes</key>\n\t<array>\n\t\t<dict>\n'
        '\t\t\t<array>\n\t\t\t\t<string>old</string>\n\t\t\t</array>\n'
        '\t\t</dict>\n\t</array>\n$tail';

    expect(InfoPlistFormat(config, old).text, first);
    expect(InfoPlistFormat(config, first).text, first);
  });
}
