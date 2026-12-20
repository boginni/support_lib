import 'dart:io';

import 'package:feature_custom_file_picker/feature_custom_file_picker.dart';
import 'package:feature_custom_file_picker/src/data/xdg_user_dirs_format.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_io/platform_io.dart';

void main() {
  const source = LocalFileBrowserSource();
  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('picker'));
  tearDown(() => folder.deleteSync(recursive: true));

  test(
    'given a folder with a file, a folder, a link to it and a broken link '
    'when it is listed '
    'then the link counts as a folder and the broken one is left out',
    () async {
      File('${folder.path}/a.txt').writeAsStringSync('hello');
      Directory('${folder.path}/b').createSync();
      Link('${folder.path}/c').createSync('${folder.path}/b');
      Link('${folder.path}/d').createSync('${folder.path}/gone');

      final entries = {
        for (final e in await source.list(folder.path)) e.name: e,
      };

      expect(entries.keys.toSet(), {'a.txt', 'b', 'c'});
      expect(entries['a.txt']!.size, 5);
      expect(entries['b']!.isFolder, isTrue);
      expect(entries['c']!.isFolder, isTrue);
    },
    skip: Platform.isWindows,
  );

  test(
    'given a folder that exists '
    'when it is created again '
    'then it fails and the folder is kept',
    () async {
      final created = await source.createFolder(folder.path, 'new');
      expect(await source.folderExists(created), isTrue);

      await expectLater(
        source.createFolder(folder.path, 'new'),
        throwsA(isA<LocalFileException>()),
      );
    },
  );

  test('given a user-dirs file in Portuguese then its folders are found', () {
    expect(
      const XdgUserDirsFormat().parse(
        '# comment\n'
        r'XDG_MUSIC_DIR="$HOME/Música"'
        '\n'
        'XDG_DOWNLOAD_DIR="/data/Baixados"\n'
        r'XDG_TEMPLATES_DIR="$HOME/Modelos"',
        home: '/home/me',
      ),
      {
        FilePlaceKindEnum.music: '/home/me/Música',
        FilePlaceKindEnum.downloads: '/data/Baixados',
      },
    );
  });
}
