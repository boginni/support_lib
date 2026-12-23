# feature_support_lib

Packages shared by every project: the common infrastructure (results and failures, typed routes) and features that more than one app needs (file picking). It grows one package at a time, as projects need them.

| Package | Holds |
| --- | --- |
| `error_handler_with_result` | `Result<T>`, the `Failure` hierarchy (platform failures included) and `Stream.toResultStream()`. Pure Dart. |
| `custom_go_router` | Typed routes over `go_router`: `AppRouteConfig`, `AppRoute`, `goToRoute` / `pushRoute`. |
| `feature_file_picker` | Native dialogs to pick a file, several files, a folder or a save location (`FilePicker`, `FileSelectorFilePicker`). |
| `feature_url_opener` | Opens a link outside the app, in the browser or the app that handles it (`UrlOpener`, `UrlLauncherUrlOpener`). |
| `feature_open_with` | "Open with" on desktops: the files and folders opened with the app, one copy running, the types and icons declared in `pubspec.yaml` (`dart run feature_open_with:generate`) and the app registered with the system (`OpenWithReceiver`, `OpenWithRegistration`). |
| `feature_custom_file_picker` | The same `FilePicker`, drawn by the app, with plugins for icons and previews in its rows (`CustomFilePicker`, `FilePickerPlugin`). |
| `feature_program_logos` | Logos for programs by process name (Python, Dart, Caddy, PostgreSQL, parts of Linux…): the SVGs, `ProgramLogoFormat` (which logo a name gets) and `ProgramLogoWidget`. |
| `architecture_lints` | The architecture rules as linters, run by `dart analyze`. Turned on in each project's `analysis_options.yaml`, not a dependency. |

Not here: assets, design tokens and design-system widgets. They grow with each project and stay in it.

## Using a package

Projects sit next to this repo and depend on it by path:

```yaml
dependencies:
  feature_file_picker:
    path: ../feature_support_lib/packages/feature_file_picker
```

Projects build against whatever is in this folder, uncommitted changes included. Once the repo has a remote, switch to git dependencies pinned to a tag, so each project picks when to move to a new version:

```yaml
  feature_file_picker:
    git:
      url: <remote>
      path: packages/feature_file_picker
      ref: feature_file_picker-v0.1.0
```

## Commands

```bash
flutter pub get                 # from the root: one workspace
flutter analyze
cd packages/<package> && flutter test
```
