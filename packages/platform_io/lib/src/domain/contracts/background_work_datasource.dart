import 'dart:async';

import '../../data/this_platform.dart'
    if (dart.library.io) '../../data/io/this_platform_io.dart'
    if (dart.library.js_interop) '../../data/web/this_platform_web.dart'
    as this_platform;

/// A place to [run] work too long for the caller's event loop.
///
/// QUIRK: the work runs on an isolate of its own where there are isolates,
/// else in turn on the event loop, as on the web. What the work captures must
/// be sendable to an isolate.
abstract interface class BackgroundWorkDatasource {
  static BackgroundWorkDatasource forThisPlatform() =>
      this_platform.backgroundWork();

  Future<T> run<T>(FutureOr<T> Function() work);
}
