import 'package:feature_open_with/src/generator/open_with_config_exception.dart';
import 'package:feature_open_with/src/generator/open_with_config_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'open_with_config_fixture.dart';

void main() {
  test('given a feature_open_with section '
      'when it is read '
      'then every type, its MIME types and the folders are there', () {
    final config = const OpenWithConfigModel(openWithPubspec).entity;

    expect(config.appId, 'dev.example.tracker');
    expect(config.windowsProgId, 'ProjectTracker');
    expect(config.folders!.label, 'Open in Project Tracker');
    expect(config.types.first.extensions, ['board']);
    expect(config.types.first.progId, 'Board');
    expect(config.types.first.isDefault, isTrue);
    expect(config.types.first.mimeTypes.single.isDefined, isTrue);
    expect(config.types.last.mimeTypes.single.type, 'text/plain');
    expect(config.types.last.mimeTypes.single.isDefined, isFalse);
    expect(config.typesWithIcons.map((type) => type.id), ['board']);
  });

  test('given no section '
      'when it is read '
      'then it says so', () {
    expect(
      () => const OpenWithConfigModel('name: app\n').entity,
      throwsA(isA<OpenWithConfigException>()),
    );
  });
}
