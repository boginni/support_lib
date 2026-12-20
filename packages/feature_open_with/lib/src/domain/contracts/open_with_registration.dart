/// Tells the system which file types (and folders) the app opens, with their
/// icons, as `dart run feature_open_with:generate` declared them. Only Linux
/// and Windows need it: macOS reads the app's Info.plist. Anywhere else it
/// does nothing.
abstract interface class OpenWithRegistration {
  /// Does nothing when this very executable is already registered with
  /// these types. Never takes a type's default from another program.
  Future<void> register();

  Future<void> unregister();
}
