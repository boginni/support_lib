import 'dart:io';

import 'package:feature_open_with/src/generator/open_with_generator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'open_with_config_fixture.dart';

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('open_with_')
      ..createSync(recursive: true);
    Directory('${root.path}/icons').createSync();
    final png = img.encodePng(img.Image(width: 512, height: 512));
    File('${root.path}/icons/board.png').writeAsBytesSync(png);
    File('${root.path}/icons/app.png').writeAsBytesSync(png);
    File('${root.path}/pubspec.yaml').writeAsStringSync(openWithPubspec);
    Directory('${root.path}/macos/Runner').createSync(recursive: true);
    File('${root.path}/macos/Runner/Info.plist').writeAsStringSync(
      '<plist version="1.0">\n<dict>\n'
      '\t<key>CFBundleExecutable</key>\n\t<string>x</string>\n'
      '</dict>\n</plist>\n',
    );
  });

  tearDown(() => root.deleteSync(recursive: true));

  test('given a project with a feature_open_with section '
      'when the generator runs twice '
      'then the assets, icons and Info.plist are written, the same each time, '
      'and the Linux script is valid bash', () {
    OpenWithGenerator(root).run();
    final folder = '${root.path}/assets/open_with';
    final names = Directory(folder)
        .listSync(recursive: true)
        .map((entry) => entry.path.substring(folder.length + 1))
        .toSet();
    final manifest = File('$folder/manifest.json').readAsStringSync();

    OpenWithGenerator(root).run();

    expect(
      names,
      containsAll([
        'manifest.json',
        'open_with_linux.sh',
        'open_with_windows.ps1',
        'mime.xml',
        'app_icon.png',
        'board/16.png',
        'board/256.png',
        'board/icon.ico',
      ]),
    );
    expect(
      File('${root.path}/pubspec.yaml').readAsStringSync(),
      contains(
        '  assets:\n    - assets/open_with/\n    - assets/open_with/board/\n',
      ),
    );
    expect(names.where((name) => name.startsWith('plain')), isEmpty);
    expect(File('$folder/manifest.json').readAsStringSync(), manifest);
    expect(
      File('${root.path}/macos/Runner/FileIcons/board.icns').existsSync(),
      isTrue,
    );
    expect(
      File('${root.path}/macos/Runner/Info.plist').readAsStringSync(),
      contains('CFBundleDocumentTypes'),
    );
    expect(
      Process.runSync('bash', ['-n', '$folder/open_with_linux.sh']).exitCode,
      0,
    );
  });

  test('given the Linux script '
      'when it registers into a fake home and unregisters '
      'then the menu entry offers folders and every type, '
      'the default is set, and all of it goes again', () {
    OpenWithGenerator(root).run();
    final home = Directory('${root.path}/home')..createSync();
    final environment = {
      'HOME': home.path,
      'XDG_DATA_HOME': '${home.path}/share',
      'XDG_CONFIG_HOME': '${home.path}/config',
      'PATH': Platform.environment['PATH']!,
    };
    final script = '${root.path}/assets/open_with/open_with_linux.sh';

    final registered = Process.runSync(
      'bash',
      [
        script,
        'register',
        '/opt/tracker/tracker',
      ],
      environment: environment,
      includeParentEnvironment: false,
    );
    final desktop = File(
      '${home.path}/share/applications/dev.example.tracker.desktop',
    ).readAsStringSync();
    final stamp = File(
      '${home.path}/share/dev.example.tracker/open_with.stamp',
    ).readAsStringSync();

    expect(registered.exitCode, 0, reason: '${registered.stderr}');
    expect(desktop, contains('Exec="/opt/tracker/tracker" %F'));
    expect(
      desktop,
      contains(
        'MimeType=application/x-tracker-board;text/plain;inode/directory;',
      ),
    );
    expect(stamp, startsWith('/opt/tracker/tracker\n'));
    expect(
      File(
        '${home.path}/share/icons/hicolor/48x48/mimetypes/dev.example.tracker-board.png',
      ).existsSync(),
      isTrue,
    );

    final unregistered = Process.runSync(
      'bash',
      [script, 'unregister'],
      environment: environment,
      includeParentEnvironment: false,
    );

    expect(unregistered.exitCode, 0);
    expect(
      File(
        '${home.path}/share/applications/dev.example.tracker.desktop',
      ).existsSync(),
      isFalse,
    );
  });

  test('given the assets in a package the app depends on by path '
      'when the generator runs '
      'then they are written and listed there, not in the app', () {
    final package = Directory('${root.path}/packages/tracker_assets')
      ..createSync(recursive: true);
    File('${package.path}/pubspec.yaml').writeAsStringSync(
      'name: tracker_assets\nflutter:\n  assets:\n    - assets/images/\n',
    );
    File('${root.path}/pubspec.yaml').writeAsStringSync(
      openWithPubspec
          .replaceFirst(
            'flutter:\n  assets:\n    - assets/open_with/\n',
            'dependencies:\n  tracker_assets:\n    path: packages/tracker_assets\n',
          )
          .replaceFirst(
            '  app_icon:',
            '  assets:\n    package: tracker_assets\n    folder: assets/open_with\n  app_icon:',
          ),
    );

    OpenWithGenerator(root).run();

    expect(
      File('${package.path}/assets/open_with/board/48.png').existsSync(),
      isTrue,
    );
    expect(Directory('${root.path}/assets').existsSync(), isFalse);
    expect(
      File('${package.path}/pubspec.yaml').readAsStringSync(),
      '''
name: tracker_assets
flutter:
  assets:
    - assets/images/
    - assets/open_with/
    - assets/open_with/board/
''',
    );
  });
}
