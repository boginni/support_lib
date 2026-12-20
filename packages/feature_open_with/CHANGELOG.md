## 0.1.0

- `OpenWithReceiver` and `MethodChannelOpenWithReceiver`: the paths the app starts with and the ones sent while it runs, files and folders (`OpenedPathEntity`), from Linux, Windows and macOS runners.
- `feature_open_with_handle_command_line` (Linux) and `FeatureOpenWithSendToRunningApp` (Windows): the app runs once.
- `dart run feature_open_with:generate`: the types and icons from `pubspec.yaml`, for Linux, Windows and macOS, bundled in the app or its assets package, a folder per type, listed under `flutter: assets:` by the generator.
- `OpenWithRegistration` and `ScriptOpenWithRegistration`: the app registers itself on Linux and Windows.
