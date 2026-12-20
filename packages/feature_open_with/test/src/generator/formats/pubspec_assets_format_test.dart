import 'package:feature_open_with/src/generator/formats/pubspec_assets_format.dart';
import 'package:feature_open_with/src/generator/open_with_config_exception.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const pubspec = '''
name: app
flutter:
  uses-material-design: true
  assets:
    - assets/images/
    - assets/open_with/
    - assets/open_with/gone/
    - assets/levels/

  shaders:
    - shaders/glow.frag
feature_open_with:
  assets:
    folder: assets/open_with
''';

  test('given a pubspec listing an old type folder '
      'when the folders are listed '
      "then they take the old entries' place and the rest stays", () {
    final text = const PubspecAssetsFormat(
      pubspec,
      root: 'assets/open_with',
      folders: ['assets/open_with', 'assets/open_with/score'],
    ).text;

    expect(text, '''
name: app
flutter:
  uses-material-design: true
  assets:
    - assets/images/
    - assets/open_with/
    - assets/open_with/score/
    - assets/levels/

  shaders:
    - shaders/glow.frag
feature_open_with:
  assets:
    folder: assets/open_with
''');
  });

  test('given a pubspec with no flutter: assets: list '
      'when the folders are listed '
      "then it says so, never taking another section's assets:", () {
    const noList =
        'name: app\nflutter:\n  uses-material-design: true\n'
        'feature_open_with:\n  assets:\n    folder: assets/open_with\n';

    expect(
      () => const PubspecAssetsFormat(
        noList,
        root: 'assets/open_with',
        folders: ['assets/open_with'],
      ).text,
      throwsA(isA<OpenWithConfigException>()),
    );
  });
}
