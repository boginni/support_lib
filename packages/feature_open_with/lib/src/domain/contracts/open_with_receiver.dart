import '../entities/opened_path_entity.dart';

/// The files and folders the system gives the app: "Open with" in a file
/// manager, or paths passed when it starts. Only desktops send any.
abstract interface class OpenWithReceiver {
  /// What the app was started to open; empty when it was started by itself.
  Future<List<OpenedPathEntity>> launchPaths();

  /// What is sent while the app runs: a second start hands its paths to the
  /// copy running and ends. The runner holds them until this is listened to.
  Stream<OpenedPathEntity> openedPaths();
}
