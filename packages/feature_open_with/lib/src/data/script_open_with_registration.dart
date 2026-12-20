import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:platform_io/platform_io.dart';

import '../domain/contracts/open_with_registration.dart';
import 'open_with_registration_exception.dart';

/// Runs the script the generator wrote into the app's assets
/// (`open_with_linux.sh`, `open_with_windows.ps1`), the same one an install
/// script runs. The script leaves a stamp (this executable and the types'
/// hash) in the app's data folder; while it matches, nothing is run.
class ScriptOpenWithRegistration implements OpenWithRegistration {
  const ScriptOpenWithRegistration({
    required this.host,
    required this.files,
    required this.processes,
    this.assetsFolder = 'assets/open_with',
    this.channel = const MethodChannel('feature_open_with'),
  });

  final HostPlatformDatasource host;
  final FileSystemDatasource files;
  final ProcessDatasource processes;

  /// As listed under `flutter: assets:` and in `feature_open_with: assets:`.
  final String assetsFolder;
  final MethodChannel channel;

  @override
  Future<void> register() async {
    final platform = host.platform;

    if (platform != HostPlatformEnum.linux &&
        platform != HostPlatformEnum.windows) {
      return;
    }

    final bundle = await channel.invokeMapMethod<String, String>('bundle');
    final executable = bundle!['executable']!;
    final folder = assetsFolder
        .split('/')
        .where((part) => part.isNotEmpty)
        .fold(bundle['assets']!, files.join);
    final manifest =
        jsonDecode(await files.readString(files.join(folder, 'manifest.json')))
            as Map<String, Object?>;
    final stamp = _stampPath(manifest['app_id']! as String);

    final isAlreadyRegistered =
        stamp != null &&
        files.fileExists(stamp) &&
        (await files.readString(stamp)).trim() ==
            '$executable\n${manifest['stamp']}';

    if (isAlreadyRegistered) {
      return;
    }

    await _runScript(folder, 'register', executable);
  }

  @override
  Future<void> unregister() async {
    final platform = host.platform;

    if (platform != HostPlatformEnum.linux &&
        platform != HostPlatformEnum.windows) {
      return;
    }

    final bundle = await channel.invokeMapMethod<String, String>('bundle');
    final folder = assetsFolder
        .split('/')
        .where((part) => part.isNotEmpty)
        .fold(bundle!['assets']!, files.join);

    await _runScript(folder, 'unregister', bundle['executable']!);
  }

  String? _stampPath(String appId) {
    final environment = host.environment;
    final dataFolder = host.platform == HostPlatformEnum.windows
        ? environment['LOCALAPPDATA']
        : environment['XDG_DATA_HOME'] ??
              (host.homeFolder == null
                  ? null
                  : files.join(
                      files.join(host.homeFolder!, '.local'),
                      'share',
                    ));

    return dataFolder == null
        ? null
        : files.join(files.join(dataFolder, appId), 'open_with.stamp');
  }

  Future<void> _runScript(
    String folder,
    String action,
    String executable,
  ) async {
    final result = host.platform == HostPlatformEnum.windows
        ? await processes.run('powershell.exe', [
            '-NoProfile',
            '-NonInteractive',
            '-ExecutionPolicy',
            'Bypass',
            '-WindowStyle',
            'Hidden',
            '-File',
            files.join(folder, 'open_with_windows.ps1'),
            action,
            executable,
          ])
        : await processes.run('bash', [
            files.join(folder, 'open_with_linux.sh'),
            action,
            executable,
          ]);

    if (result.exitCode != 0) {
      throw OpenWithRegistrationException(
        '$action failed (${result.exitCode}): ${result.stderr}',
      );
    }
  }
}
