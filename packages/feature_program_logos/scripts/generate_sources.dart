import 'dart:io';

Future<void> main() async {
  final names = [
    await for (final file in Directory('assets/programs').list())
      if (file.path.endsWith('.svg')) file.uri.pathSegments.last,
  ]..sort();
  final buffer = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND')
    ..writeln(
      '// Run `dart run scripts/generate_sources.dart` after changing assets/programs/.',
    )
    ..writeln()
    ..writeln('class ProgramLogoAssets {')
    ..writeln('  const ProgramLogoAssets._();')
    ..writeln()
    ..writeln(
      "  static const _prefix = 'packages/feature_program_logos/assets/programs';",
    );

  for (final name in names) {
    final words = name.replaceAll('.svg', '').split('_');
    final variable = [
      words.first,
      for (final word in words.skip(1))
        '${word[0].toUpperCase()}${word.substring(1)}',
      'Svg',
    ].join();

    buffer
      ..writeln()
      ..writeln("  static const String $variable = '\$_prefix/$name';");
  }

  buffer.writeln('}');
  await File(
    'lib/src/domain/program_logo_assets.g.dart',
  ).writeAsString('$buffer');
}
