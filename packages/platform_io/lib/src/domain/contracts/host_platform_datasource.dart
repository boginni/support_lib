import '../../data/this_platform.dart'
    if (dart.library.io) '../../data/io/this_platform_io.dart'
    if (dart.library.js_interop) '../../data/web/this_platform_web.dart'
    as this_platform;
import '../entities/host_platform_enum.dart';

abstract interface class HostPlatformDatasource {
  static HostPlatformDatasource forThisPlatform() =>
      this_platform.hostPlatform();

  HostPlatformEnum get platform;

  /// The [platform]'s environment variables, empty where it has none.
  Map<String, String> get environment;

  String get pathSeparator;

  /// The home folder from [environment]'s HOME, else USERPROFILE, or null.
  String? get homeFolder;

  /// The [platform]'s temporary folder, or null where there is none.
  String? get temporaryFolder;
}
