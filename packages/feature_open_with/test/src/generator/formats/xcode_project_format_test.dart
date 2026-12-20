import 'package:feature_open_with/src/generator/formats/xcode_project_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const project = '''
/* Begin PBXBuildFile section */
		33CC10F32044A3C60003C045 /* Assets.xcassets in Resources */ = {isa = PBXBuildFile; };
/* End PBXBuildFile section */
/* Begin PBXFileReference section */
/* End PBXFileReference section */
			children = (
				33CC10F22044A3C60003C045 /* Assets.xcassets */,
			);
			files = (
				33CC10F32044A3C60003C045 /* Assets.xcassets in Resources */,
			);
''';

  test('given an icon the project lacks '
      'when it is added '
      'then it has a reference, a build file, a group entry and a resource, '
      'and a second run changes nothing', () {
    final text = const XcodeProjectFormat(
      project,
      iconNames: ['midi.icns'],
      iconsFolder: 'Runner/FileIcons',
    ).text;

    expect('/* midi.icns */'.allMatches(text), hasLength(3));
    expect('/* midi.icns in Resources */'.allMatches(text), hasLength(2));
    expect(text, contains('path = Runner/FileIcons/midi.icns;'));
    expect(
      XcodeProjectFormat(
        text,
        iconNames: const ['midi.icns'],
        iconsFolder: 'Runner/FileIcons',
      ).text,
      text,
    );
  });
}
