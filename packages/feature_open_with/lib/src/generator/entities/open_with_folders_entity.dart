/// Folders opened with the app. Never the default: that would take them from
/// the file manager.
class OpenWithFoldersEntity {
  const OpenWithFoldersEntity({required this.label});

  /// The right-click menu's text on Windows, the type's name on macOS.
  final String label;
}
