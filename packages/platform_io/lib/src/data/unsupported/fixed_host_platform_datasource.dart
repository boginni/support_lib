import '../../domain/contracts/host_platform_datasource.dart';
import '../../domain/entities/host_platform_enum.dart';

/// A [HostPlatformDatasource] with no environment and no folders of its own.
class FixedHostPlatformDatasource implements HostPlatformDatasource {
  const FixedHostPlatformDatasource(this.platform);

  @override
  final HostPlatformEnum platform;

  @override
  Map<String, String> get environment => const {};

  @override
  String get pathSeparator => '/';

  @override
  String? get homeFolder => null;

  @override
  String? get temporaryFolder => null;
}
