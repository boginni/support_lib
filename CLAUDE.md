# CLAUDE.md

Rules for changing this repository: Flutter packages shared by every project. See `README.md` for the list of packages and how projects depend on them.

## What belongs here

Code that more than one project uses, or is about to:
- **Common infrastructure:** results and failures, routing, and the like.
- **Features:** a capability an app offers, wrapped so any app can drop it in (picking files, and later others). Name feature packages `feature_<name>`.
- **Not here:** assets, design tokens and design-system widgets. They grow with each project and stay in it. Strings, themes, business rules and server formats stay in the apps too.
- **Grow one package at a time.** Add a package when a project needs it, starting from the best version found in the projects, not from a wish list.
- **A package never parses an app's formats.** Each app builds the package's entities in its own data layer.
- **Moving something in here:** move it, don't copy it. The app then depends on this repo, and its old copy is deleted in the same change (in that app's own session).
- **Changing something:** change it here, never in an app's copy. If an app needs something different, the package grows to support it (an injected interface, an option), and that app's code stays out of it.

## The consumers come first

The projects that use these packages:
- `../project_tracker` (`feature_file_picker`, `feature_custom_file_picker`)
- `../music_lib` (`feature_custom_file_picker`, in its `media_file_picker`)
- `../vaibe_piano` and `../music_transcriber` (`feature_file_picker`, `feature_custom_file_picker`; `feature_open_with` in `../vaibe_piano`)
- `../resource_monitor` (`feature_custom_file_picker`, only its components, in its `packages/feature_storage`; `feature_program_logos`)
- `../ec2_manager` and `../project_tracker` (`feature_program_logos`)
- `../feature_lib` (`error_handler_with_result` in its feature packages too, so a change there reaches every project using those; `feature_url_opener` in its `feature_auth`)
- Every project below and above (`architecture_lints`, through `plugins:` in their `analysis_options.yaml`: a stricter rule there shows up as warnings, never as a broken build). List them with `grep -l architecture_lints ../*/analysis_options.yaml ../*/xpackages/*/analysis_options.yaml`
- `error_handler_with_result` and `custom_go_router`: every Flutter project next to this folder built from `../app_template`, and the template itself. List them with `grep -l feature_support_lib ../*/pubspec.yaml ../*/packages/*/pubspec.yaml ../*/xpackages/*/pubspec.yaml`. `../vaibe_roles` still has its own copies: its GitHub job can't reach this folder.

Add a project here when it starts depending on a package. A change here can break any of them, so:
- **After changing a package's API,** run `flutter analyze` (and the tests that touch it) in every project that depends on it. Report what broke. Don't fix a project unasked: another session may be working in it.
- **Name each API change in the package's `CHANGELOG.md`,** so a project's session knows what moved.
- **Prefer adding over changing.** A new option or interface keeps the projects building; renaming or removing breaks them all at once.

## Package rules

- **Exportable as is:**
  - Each package has its own `pubspec.yaml` (`resolution: workspace`), `README.md`, `CHANGELOG.md`, `LICENSE` and barrel file `lib/<package>.dart`. `architecture_lints` has `lib/main.dart` instead and isn't in the workspace: the analyzer loads it, with versions that match the Dart SDK's.
  - A package never imports an app, or another package's `lib/src`. Packages here may depend on each other only when it clearly pays off; say why in the README.
- **Structure,** in layers, as in `feature_file_picker`:
  - `domain/`: `entities/` (immutable data, value equality where it's compared) and `contracts/` (interfaces such as `FilePicker`). No Flutter widgets, no I/O, unit-tested.
  - `data/`: what implements the contracts and touches I/O, plugins or SDKs (`FileSelectorFilePicker`).
  - `ui/`, only when the feature has widgets: `entities/` (texts and colors the app passes in), `controllers/` (stores and `const` controllers), `components/` and `views/`.
  - `error_handler_with_result` and `custom_go_router` predate this and stay flat.
- **Everything is injectable:** apps depend on the contract and inject the implementation, so their tests can pass a fake. Anything app-specific (labels, colors, paths) arrives through a parameter.
- **No hard-coded UI text.** Packages have no l10n; the app passes its translated strings in.
- **Stores hold all state; controllers are `const`.** When a package has widgets, the store holds everything that affects what the user sees (and any `ScrollController`, `TextEditingController`, `FocusNode`), widgets keep no variables of their own, and a store with several screens uses a sealed state, one component per state.
- **Constructors run no logic,** in any class: they only assign fields and create the objects the class owns in field initializers. Work starts in an explicit method the caller chooses to call. `analysis_options.yaml` turns `prefer_constructors_over_static_methods` off for this.

## Code style

- Follow `analysis_options.yaml`.
- No `///` doc comments or explanatory comments, except for something truly non-obvious: a measured threshold, a quirk, a workaround.
- Enum types end with `Enum` and live in a file named after them. Generated code is exempt.
- Small single-purpose classes; split rather than grow.
- Tests mirror `lib/` under `test/src/` and are named `given ... when ... then ...`. Plugins are faked through their platform interface (`FileSelectorPlatform.instance`).

## Git

- Branch `main`.
- Commit only when the current request asks for it.
- Once there's a remote, tag releases per package (`feature_file_picker-v0.1.0`) for the projects' git dependencies.
