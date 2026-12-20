// ignore_for_file: avoid_print

import 'dart:io';

import 'package:feature_open_with/src/generator/open_with_config_exception.dart';
import 'package:feature_open_with/src/generator/open_with_generator.dart';

/// `dart run feature_open_with:generate`, from the app's folder.
void main() {
  try {
    OpenWithGenerator(Directory.current).run();
  } on OpenWithConfigException catch (e) {
    print(e);
    exitCode = 1;
  }
}
