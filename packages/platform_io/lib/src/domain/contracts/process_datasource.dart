import '../../data/this_platform.dart'
    if (dart.library.io) '../../data/io/this_platform_io.dart'
    if (dart.library.js_interop) '../../data/web/this_platform_web.dart'
    as this_platform;
import '../entities/process_result_entity.dart';
import '../entities/started_process_entity.dart';
import '../exceptions/local_process_exception.dart';

/// The processes this platform can [run] and [start].
///
/// Both throw a [LocalProcessException] when a process can't be started, as
/// everywhere on the web.
abstract interface class ProcessDatasource {
  static ProcessDatasource forThisPlatform() => this_platform.processes();

  Future<ProcessResultEntity> run(
    String command,
    List<String> arguments, {
    Map<String, String>? environment,
  });

  Future<StartedProcessEntity> start(
    String command,
    List<String> arguments, {
    Map<String, String>? environment,
  });
}
