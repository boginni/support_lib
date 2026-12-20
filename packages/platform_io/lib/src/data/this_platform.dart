import '../domain/contracts/background_work_datasource.dart';
import '../domain/contracts/file_system_datasource.dart';
import '../domain/contracts/host_platform_datasource.dart';
import '../domain/contracts/process_datasource.dart';
import '../domain/entities/host_platform_enum.dart';
import 'unsupported/fixed_host_platform_datasource.dart';
import 'unsupported/inline_background_work_datasource.dart';
import 'unsupported/unsupported_file_system_datasource.dart';
import 'unsupported/unsupported_process_datasource.dart';

/// Returns a [HostPlatformDatasource] where there is neither dart:io nor a browser.
HostPlatformDatasource hostPlatform() =>
    const FixedHostPlatformDatasource(HostPlatformEnum.other);

FileSystemDatasource fileSystem() => const UnsupportedFileSystemDatasource();

ProcessDatasource processes() => const UnsupportedProcessDatasource();

BackgroundWorkDatasource backgroundWork() =>
    const InlineBackgroundWorkDatasource();
