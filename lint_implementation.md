# architecture_lints in feature_support_lib (2026-12-20)

This repo didn't use its own plugin. `analysis_options.yaml` now turns on all
48 rules (`path: packages/architecture_lints`). Nothing is excluded.

| | Before | After |
| --- | --- | --- |
| The 7 packages | 430 | ~115 |
| `architecture_lints`' own source | 401 | 285 (only blank lines fixed) |

`flutter test` passes in every package with tests. `dart analyze` shows no
warnings or errors.

## What changed

- **Blank-line rules:** fixed everywhere by a script, then `dart format`.
- **Names:** locals and private methods renamed (`found` → `fileStat`,
  `_save` → `_saveFile`, one-letter names, `entry` → `fileEntry`…).
- **Negations and checks:** `!x` became `x == false`, or a named local; nested
  ternaries became `if`/`else`; `if`/`for` inside collections became `where`.
- **`platform_io`:** every doc rewritten in Flutter's shape;
  `copyFile`/`rename` take `sourcePath`, `targetPath`. The static `_message`
  became a top-level const.
- **`feature_custom_file_picker`:**
  - `FileBrowserStore.isOpen` added, so `!store.closed` is gone.
  - `XdgUserDirs` is now `XdgUserDirsFormat`, a `const` class (not exported).
  - `FileEntryTapComponent`, `FilePathPartComponent` and
    `FileBrowserStateComponent` split out of the components and view (not
    exported). This removes a comment, a record, a widget method and two
    `max_lines`.
- **CHANGELOGs:** updated in `platform_io` and `feature_custom_file_picker`.

## Left as it was, on purpose

- **`class_says_what` on public API:**
  - `Result`, `Failure`, `TimeoutFailure`, `FilePicker`, `UrlOpener`,
    `AppRoute`, `AppRouteConfig`, `RouteTransition`, `RouteWrapper`,
    `CustomFilePicker`, `FilePickerPlugin`, `OpenWithReceiver`…
  - Renaming them breaks every project, and CLAUDE.md says to prefer adding.
  - CLAUDE.md also *asks* for contract names like `FilePicker`, so the lint
    and CLAUDE.md disagree. Should `abstractSuffixes` accept a contract in
    `domain/contracts/`?
- **Public parameter and getter names:**
  - `hidden`, `foldersOnly`, `namingFolder`, `add:`, `on:` (`name_what_it_is`).
  - `entry` in `FilePickerPlugin.icon` and `preview`: apps override those, so
    a rename would warn in their code.
- **`Result.failureFromCatch`** (`avoid_constructor_logic`): a static method
  would break `Result<void>.failureFromCatch` (4 calls across projects). Only
  its parameters were renamed.
- **`FileEntryFilter`** (`avoid_static_classes`): it is exported.
- **`use_caught_error` (4):** each one swallows on purpose
  (`MissingPluginException`, `PlatformException` → `false`,
  `LocalFileException` → no devices). An exception list in the rule (or
  `// ignore:`) would fit better than inventing a use.
- **`store_state_names` on `FileBrowserStoreListedState`:** a sealed middle
  class shared by Empty and Success. This looks like a false positive.
- **`avoid_widget_methods`:** `AppRoute.toScreen`, `FilePickerPlugin.icon` and
  `preview` *are* the API: a route or a plugin hands widgets back.
- **`feature_open_with`'s generator** (`lib/src/generator`, ~45 findings):
  - It is a dev-time tool run from `bin/`, so `avoid_dart_io` probably needs
    an exception there.
  - I only renamed its private helpers; the rest is untouched.
- **`StartedProcessEntity.kill`'s doc:** a `bool Function()` field has nothing
  to point a `[reference]` at.

## About the lints themselves

- **Every finding is reported twice** by `dart analyze` (831 pairs, all
  exactly 2). It might be the plugin registered twice, or the workspace root
  plus a package context.
- **`dart analyze` run inside a package folder reports nothing** from the
  plugin; only from the repo root. Maybe expected, but surprising.
- **The plugin's own source** fails 104 `class_says_what`: `_Visitor`, and
  rules named after themselves. Should `packages/architecture_lints` be
  excluded, or `Visitor`/`Rule` be added to the suffixes? I didn't decide that
  for you.
- **`doc_comment_shape`:**
  - 12 words is tight for summaries that carry a `[reference]`.
  - A doc that states a contract ("null when nothing is there") either becomes
    a `QUIRK:` or loses information.
  - Many short member docs in `feature_open_with` were left unchanged.
- **Shared `/tmp` files:** other broadcast sessions wrote to the same
  `/tmp/an.txt` I used at first. Worth telling broadcast sessions to use unique
  temp paths.
