import 'package:feature_open_with/src/generator/formats/mime_info_format.dart';
import 'package:feature_open_with/src/generator/open_with_config_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../open_with_config_fixture.dart';

void main() {
  test('given a defined type and a known one '
      'when the MIME package is written '
      'then only the defined one is in it, with its icon', () {
    final text = MimeInfoFormat(
      const OpenWithConfigModel(openWithPubspec).entity,
    ).text!;

    expect(text, contains('<mime-type type="application/x-tracker-board">'));
    expect(text, contains('<icon name="dev.example.tracker-board"/>'));
    expect(text, contains('<sub-class-of type="application/json"/>'));
    expect(text, contains('<glob pattern="*.board"/>'));
    expect(text, isNot(contains('text/plain')));
  });
}
