# feature_program_logos

Which program a process is, by its name: the logo of its runtime (Python, Dart, Node, Java…), its tool (git, docker, nginx) or the part of the system it belongs to (audio, network, desktop), bundled as SVGs.

```dart
const logos = ProgramLogoFormat();

logos.logoOf('python3.14');           // ProgramLogoAssets.pythonSvg
logos.logoOf('gnome-keyring-daemon'); // ProgramLogoAssets.systemKeySvg
logos.logoOf('my_server');            // null

ProgramLogoWidget(
  logoAsset: logos.logoOf(processName),
  fallback: const Icon(Icons.apps_outlined),
);
```

- `logoOf` tries runtimes, then tools, then parts of the system by how their names begin (the first match wins, so `gnome-keyring` comes before `gnome-`). `programNameOf` strips versions and decorations first (`python3.14` → `python`, `-bash` → `bash`, `sshd:` → `sshd`).
- `runtimeLogoOf` and `systemLogoOf` take several names (a process's program, its script, its parent) and return the first that fits; `kernelLogo` is Linux's.
- Asset paths are `ProgramLogoAssets` constants (`packages/feature_program_logos/assets/programs/…`), so `SvgPicture.asset` and `rootBundle.load` both take them.
- Depends on `flutter_svg` for `ProgramLogoWidget`.

## Assets

`assets/programs/`, from `resource_monitor`'s `monitor_assets` (see `THIRD_PARTY_LICENSES.md`). After adding or renaming one, run `dart run scripts/generate_sources.dart` to rewrite `ProgramLogoAssets`.

Used by `../resource_monitor`, `../ec2_manager` and `../project_tracker`.
