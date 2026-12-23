import 'package:feature_custom_file_picker/feature_custom_file_picker.dart';
import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_file_browser_source.dart';
import '../../fixtures/texts_fixture.dart';

class _StarPlugin extends FilePickerPlugin {
  final shown = <int>[];
  bool gone = false;
  bool ready = false;

  @override
  Future<void> folderShown(List<FileEntryEntity> entries) async {
    shown.add(entries.length);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    ready = true;
  }

  @override
  Widget? icon(BuildContext context, FileEntryEntity entry) =>
      ready && entry.name == 'a.mid' ? const Icon(Icons.star) : null;

  @override
  Widget? preview(BuildContext context, FileEntryEntity entry) =>
      entry.isFolder ? null : Text('preview of ${entry.name}');

  @override
  void closed() => gone = true;
}

void main() {
  const midi = FileTypeGroupEntity(label: 'MIDI', extensions: ['mid']);
  final navigator = GlobalKey<NavigatorState>();

  Future<CustomFilePicker> pump(
    WidgetTester tester, {
    List<FilePickerPlugin> plugins = const [],
    bool showsHiddenFiles = false,
  }) async {
    await tester.binding.setSurfaceSize(const Size(1100, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(navigatorKey: navigator, home: const Scaffold()),
    );
    return CustomFilePicker(
      navigatorKey: navigator,
      texts: (_) => textsFixture,
      plugins: plugins,
      showsHiddenFiles: showsHiddenFiles,
      source: FakeFileBrowserSource({
        '/home': ['music/', 'readme.txt', 'old.mid'],
        '/home/music': ['a.mid', 'b.mid', 'c.mp3', '.secret.mid'],
      }),
    );
  }

  Future<void> doubleClick(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'given a type of file '
    'when a folder is opened and a file in it double clicked '
    'then only that type shows, and the file is picked',
    (tester) async {
      final picker = await pump(tester);
      final picked = picker.pickFile(types: [midi]);
      await tester.pumpAndSettle();
      expect(find.text('readme.txt'), findsNothing);

      await doubleClick(tester, find.text('music'));
      expect(find.text('c.mp3'), findsNothing);
      expect(find.text('.secret.mid'), findsNothing);
      await doubleClick(tester, find.text('a.mid'));

      expect(
        await picked,
        const PickedFileEntity(path: '/home/music/a.mid', name: 'a.mid'),
      );

      final again = picker.pickFile();
      await tester.pumpAndSettle();
      expect(find.text('a.mid'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(await again, isNull);
    },
  );

  testWidgets(
    'given several files are picked '
    'when two are checked '
    'then both are returned',
    (tester) async {
      final picker = await pump(tester);
      final picked = picker.pickFiles(initialDirectory: '/home/music');
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Checkbox).at(0));
      await tester.pump();
      await tester.tap(find.byType(Checkbox).at(1));
      await tester.pump();
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect((await picked).map((f) => f.name), ['a.mid', 'b.mid']);
    },
  );

  testWidgets(
    'given the search '
    'when a name is typed and Down and Enter pressed '
    'then the file left is picked',
    (tester) async {
      final picker = await pump(tester);
      final picked = picker.pickFile(initialDirectory: '/home/music');
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'b.');
      await tester.pump();
      expect(find.text('a.mid'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect((await picked)?.name, 'b.mid');
    },
  );

  testWidgets(
    'given a folder is picked '
    'when one is created '
    'then it opens, and confirming picks it',
    (tester) async {
      final picker = await pump(tester);
      final picked = picker.pickDirectory(initialDirectory: '/home');
      await tester.pumpAndSettle();
      expect(find.text('old.mid'), findsNothing);

      await tester.tap(find.byTooltip('New folder'));
      await tester.pump();
      await tester.enterText(
        find.widgetWithText(TextField, 'Folder name'),
        'mine',
      );
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      expect(find.text('Nothing here'), findsOneWidget);
      await tester.tap(find.text('Select folder'));
      await tester.pumpAndSettle();

      expect(await picked, '/home/mine');
    },
  );

  testWidgets(
    'given a file is saved over another '
    'when it is confirmed '
    'then it asks first, and takes a second confirmation',
    (tester) async {
      final picker = await pump(tester);
      final picked = picker.pickSaveLocation(
        initialDirectory: '/home/music',
        suggestedName: 'a.mid',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('a.mid already exists'), findsOneWidget);
      await tester.tap(find.text('Replace'));
      await tester.pumpAndSettle();

      expect(await picked, '/home/music/a.mid');
    },
  );

  testWidgets(
    'given a plugin '
    'when a folder is shown '
    'then its icons come once it is ready, its previews under the files, '
    'and it is told when the picker closes',
    (tester) async {
      final plugin = _StarPlugin();
      final picker = await pump(tester, plugins: [plugin]);
      final picked = picker.pickFile(initialDirectory: '/home/music');
      await tester.pumpAndSettle();

      expect(plugin.shown, [4]);
      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(find.text('preview of b.mid'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await picked;
      expect(plugin.gone, isTrue);
    },
  );

  testWidgets(
    'given a folder that can not be read '
    'when it is opened '
    'then it says so, and the places still work',
    (tester) async {
      final picker = await pump(tester);
      final picked = picker.pickFile(initialDirectory: '/home');
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Up'));
      await tester.pumpAndSettle();
      expect(find.text('Could not open this folder'), findsOneWidget);
      await tester.tap(find.text('Music'));
      await tester.pumpAndSettle();
      expect(find.text('a.mid'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await picked;
    },
  );

  testWidgets(
    'given a picker that shows hidden files '
    'when a folder is opened '
    'then its hidden files show too',
    (tester) async {
      final picker = await pump(tester, showsHiddenFiles: true);
      final picked = picker.pickFile(initialDirectory: '/home/music');
      await tester.pumpAndSettle();

      expect(find.text('.secret.mid'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(await picked, isNull);
    },
  );
}
