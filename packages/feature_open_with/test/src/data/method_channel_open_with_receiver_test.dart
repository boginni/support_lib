import 'package:feature_open_with/feature_open_with.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('feature_open_with');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<String> calls;

  setUp(() {
    calls = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);

      return call.method == 'launchPaths'
          ? [
              {'path': '/scores/minuet.mxl', 'folder': false},
              {'path': '/projects/tracker', 'folder': true},
            ]
          : null;
    });
  });

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  Future<void> sendFromRunner(List<Map<String, Object>> paths) =>
      messenger.handlePlatformMessage(
        channel.name,
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('openPaths', paths),
        ),
        (_) {},
      );

  test('given the app started with a file and a folder '
      'when its launch paths are asked for '
      'then the runner gives both, each with its kind', () async {
    const receiver = MethodChannelOpenWithReceiver();

    expect(await receiver.launchPaths(), const [
      OpenedPathEntity(
        path: '/scores/minuet.mxl',
        kind: OpenedPathKindEnum.file,
      ),
      OpenedPathEntity(
        path: '/projects/tracker',
        kind: OpenedPathKindEnum.folder,
      ),
    ]);
  });

  test('given the app listening '
      'when the runner sends paths opened with it '
      'then each comes, the runner told to send them', () async {
    const receiver = MethodChannelOpenWithReceiver();
    final opened = <OpenedPathEntity>[];

    final subscription = receiver.openedPaths().listen(opened.add);
    await pumpEventQueue();
    await sendFromRunner([
      {'path': '/a.mid', 'folder': false},
      {'path': '/b', 'folder': true},
    ]);
    await pumpEventQueue();
    await subscription.cancel();

    expect(calls, ['watch']);
    expect(opened.map((path) => path.path), ['/a.mid', '/b']);
    expect(opened.last.isFolder, isTrue);
  });

  test('given no plugin, as on the web '
      'when paths are asked for '
      'then there are none and the stream ends', () async {
    messenger.setMockMethodCallHandler(channel, null);
    const receiver = MethodChannelOpenWithReceiver();

    expect(await receiver.launchPaths(), isEmpty);
    expect(await receiver.openedPaths().isEmpty, isTrue);
  });
}
