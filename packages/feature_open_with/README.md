# feature_open_with

"Open with" for desktop apps: files and folders opened with the app from the file manager, the app running once, the file types and their icons declared in `pubspec.yaml`, and the app registered with the system.

| | Linux | Windows | macOS | Web, phones |
| --- | --- | --- | --- | --- |
| Paths the app starts with | yes | yes | yes | none |
| Paths sent while it runs (one copy) | release builds | release builds | always | none |
| Folders | "Open With" | right-click verb | "Open With", Dock | none |
| Types registered by | `open_with_linux.sh` | `open_with_windows.ps1` | Info.plist | — |

## 1. Receive what is opened

```dart
const OpenWithReceiver receiver = MethodChannelOpenWithReceiver();

final launched = await receiver.launchPaths();     // what the app started with
receiver.openedPaths().listen((opened) { ... });   // what comes while it runs
```

Each `OpenedPathEntity` has its `path` and its `kind` (a file or a folder). The runner holds what comes before `openedPaths` is listened to.

### The runners

A plugin can't decide whether its app runs once, so each runner gives it a few lines.

**Linux**, `linux/runner/my_application.cc`:

```c
#include <feature_open_with/feature_open_with_plugin.h>

// local_command_line, after the arguments are kept:
self->dart_entrypoint_arguments = g_strdupv(*arguments + 1);
if (feature_open_with_handle_command_line(
        application, self->dart_entrypoint_arguments, exit_status)) {
  return TRUE;
}
// ... then the template's register and activate.

// activate: a second start without paths only shows the window there is.
if (self->window != nullptr) {
  gtk_window_present(self->window);
  return;
}

// my_application_new: one copy in release builds, beside it in debug ones.
#ifdef NDEBUG
  GApplicationFlags flags = G_APPLICATION_HANDLES_OPEN;
#else
  GApplicationFlags flags = static_cast<GApplicationFlags>(
      G_APPLICATION_HANDLES_OPEN | G_APPLICATION_NON_UNIQUE);
#endif
```

**Windows**, `windows/runner/main.cpp`, before the window is made:

```cpp
#include <feature_open_with/feature_open_with_plugin_c_api.h>

#ifdef NDEBUG
  if (FeatureOpenWithSendToRunningApp(L"dev.example.app")) {
    ::CoUninitialize();
    return EXIT_SUCCESS;
  }
#endif
```

**macOS**: nothing. `FlutterAppDelegate` hands the plugin what is opened; an `AppDelegate` that overrides `application(_:open:)` must call `super` for the files.

## 2. Declare the types and their icons

In the app's `pubspec.yaml`:

```yaml
feature_open_with:
  app_id: dev.example.app          # Linux app id, Windows mutex
  app_name: Example
  executable: example              # the binary, without .exe
  description: What the app does   # the Linux menu entry's comment
  app_icon: linux/runner/resources/app_icon.png
  assets: assets/open_with         # default: in the app
  # or in the app's assets package, a path dependency:
  # assets:
  #   package: app_assets
  #   folder: assets/open_with
  linux:
    categories: [Utility]
    keywords: [example]
  windows:
    prog_id: Example               # default: app_name in PascalCase
  folders:                         # optional; never made the default
    label: Open in Example
  types:
    - id: doc                      # names the icons: doc.icns, doc.ico, <app_id>-doc
      name: Example document
      extensions: [exd]
      icon: packaging/doc.png      # square PNG, 512 px or more
      default: true                # opened by a double click, unless the user picked another program
      prog_id: Doc                 # default: id in PascalCase
      mime_types:
        - type: application/x-example-doc   # unknown to the system: defined here
          comment: Example document
          sub_class_of: application/json
          globs: ['*.exd']
          root_xml: []                       # root elements of an XML type
        - text/plain                         # known: only offered for it
```

Then, from the app's folder:

```bash
dart run feature_open_with:generate
```

It writes:
- the assets folder, in the app or the assets package (emptied first; it holds nothing else):

  ```
  assets/open_with/
    manifest.json  open_with_linux.sh  open_with_windows.ps1  mime.xml  app_icon.png
    doc/           16.png … 512.png  icon.ico      (a folder per type with an icon)
  ```

  and lists it and every type's folder under that pubspec's `flutter: assets:` (Flutter's asset folders aren't recursive), in place of the ones it listed before;
- with a `macos/` folder: `macos/Runner/FileIcons/<id>.icns`, the Info.plist's `CFBundleDocumentTypes` (rank `Owner` for a default type, `Alternate` otherwise) and the icons in the Xcode project's resources.

Run it again after changing the section or an icon, and commit what it wrote. It prints where the app finds the folder in its bundle: `assets/open_with`, or `packages/<package>/assets/open_with` in a package.

## 3. Register with the system

On Linux and Windows the types are registered for the current user (no root, no administrator). The bundled scripts do it, either from an install script (in a package, the folder is `flutter_assets/packages/<package>/assets/open_with`):

```bash
bash "$install_dir/data/flutter_assets/assets/open_with/open_with_linux.sh" register "$install_dir/example"
bash "$install_dir/data/flutter_assets/assets/open_with/open_with_linux.sh" unregister
```

```powershell
& "$installDir\data\flutter_assets\assets\open_with\open_with_windows.ps1" register $exe
```

or from the app itself, so an app unzipped from a release registers on its first start:

```dart
final OpenWithRegistration registration = ScriptOpenWithRegistration(
  host: HostPlatformDatasource.forThisPlatform(),
  files: FileSystemDatasource.forThisPlatform(),
  processes: ProcessDatasource.forThisPlatform(),
  assetsFolder: 'assets/open_with',   // or packages/<package>/assets/open_with
);

if (kReleaseMode) await registration.register();
```

`register` runs nothing while the stamp the script left (this executable and the types' hash, in the app's data folder) matches, and never takes a type's default from a program the user picked. It does nothing on macOS (Info.plist), the web and phones. A failing script throws `OpenWithRegistrationException`.

Linux writes `~/.local/share/applications/<app_id>.desktop`, `~/.local/share/mime/packages/<app_id>.xml` and the icons into `~/.local/share/icons/hicolor`. Windows writes `HKCU\Software\Classes`: a ProgID per type, `Applications\<executable>.exe`, and the folder verb under `Directory\shell` and `Directory\Background\shell`.

## Depends on

- `platform_io`, for the processes and files `ScriptOpenWithRegistration` uses, so it builds for the web too.
- `image` and `yaml`, for the generator only.
