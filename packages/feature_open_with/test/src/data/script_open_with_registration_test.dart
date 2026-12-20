import 'package:feature_open_with/feature_open_with.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_io/platform_io.dart';

class _Host implements HostPlatformDatasource {
  const _Host(this.platform);

  @override
  final HostPlatformEnum platform;

  @override
  Map<String, String> get environment => const {};

  @override
  String get pathSeparator => '/';

  @override
  String? get homeFolder => '/home/ana';

  @override
  String? get temporaryFolder => null;
}

class _Files implements FileSystemDatasource {
  _Files(this.texts);

  final Map<String, String> texts;

  @override
  Future<String> readString(String path) async => texts[path]!;

  @override
  bool fileExists(String path) => texts.containsKey(path);

  @override
  String join(String folder, String name) => '$folder/$name';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Processes implements ProcessDatasource {
  _Processes({this.exitCode = 0});

  final int exitCode;
  final runs = <List<String>>[];

  @override
  Future<ProcessResultEntity> run(
    String command,
    List<String> arguments, {
    Map<String, String>? environment,
  }) async {
    runs.add([command, ...arguments]);

    return ProcessResultEntity(exitCode: exitCode, stdout: '', stderr: 'no');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('feature_open_with');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const assets = '/opt/app/data/flutter_assets/assets/open_with';
  const manifest = '{"app_id": "dev.x.app", "stamp": "abc"}';

  setUp(() {
    messenger.setMockMethodCallHandler(channel, (call) async {
      return call.method == 'bundle'
          ? {
              'executable': '/opt/app/app',
              'assets': '/opt/app/data/flutter_assets',
            }
          : null;
    });
  });

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('given Linux and no stamp '
      'when the app registers '
      'then the bundled script runs with this executable', () async {
    final processes = _Processes();

    await ScriptOpenWithRegistration(
      host: const _Host(HostPlatformEnum.linux),
      files: _Files({'$assets/manifest.json': manifest}),
      processes: processes,
    ).register();

    expect(processes.runs, [
      ['bash', '$assets/open_with_linux.sh', 'register', '/opt/app/app'],
    ]);
  });

  test('given the stamp of this executable and these types '
      'when the app registers '
      'then nothing runs', () async {
    final processes = _Processes();

    await ScriptOpenWithRegistration(
      host: const _Host(HostPlatformEnum.linux),
      files: _Files({
        '$assets/manifest.json': manifest,
        '/home/ana/.local/share/dev.x.app/open_with.stamp':
            '/opt/app/app\nabc\n',
      }),
      processes: processes,
    ).register();

    expect(processes.runs, isEmpty);
  });

  test('given a script that fails '
      'when the app registers '
      'then it throws', () async {
    final registration = ScriptOpenWithRegistration(
      host: const _Host(HostPlatformEnum.linux),
      files: _Files({'$assets/manifest.json': manifest}),
      processes: _Processes(exitCode: 1),
    );

    await expectLater(
      registration.register(),
      throwsA(isA<OpenWithRegistrationException>()),
    );
  });

  test('given macOS, whose Info.plist registers the types '
      'when the app registers '
      'then nothing runs', () async {
    final processes = _Processes();

    await ScriptOpenWithRegistration(
      host: const _Host(HostPlatformEnum.macos),
      files: _Files({}),
      processes: processes,
    ).register();

    expect(processes.runs, isEmpty);
  });

  test('given Windows '
      'when the app unregisters '
      'then PowerShell runs the bundled script', () async {
    final processes = _Processes();

    await ScriptOpenWithRegistration(
      host: const _Host(HostPlatformEnum.windows),
      files: _Files({}),
      processes: processes,
    ).unregister();

    expect(processes.runs.single.first, 'powershell.exe');
    expect(processes.runs.single.sublist(8), [
      '$assets/open_with_windows.ps1',
      'unregister',
      '/opt/app/app',
    ]);
  });
}
