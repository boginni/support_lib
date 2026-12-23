## Unreleased

- `CustomFilePicker.showsHiddenFiles` (false by default): whether hidden files (`.env`…) show the first time; after that the picker remembers the toolbar's toggle.
- `FileBrowserStore.isOpen`, the opposite of `closed`, so a check needs no `!`.
- Internal, for `architecture_lints`: `XdgUserDirs` is `XdgUserDirsFormat`, created
  with `const`; `FileEntryComponent`, `FilePathComponent` and `FileBrowserView`
  are split into `FileEntryTapComponent`, `FilePathPartComponent` and
  `FileBrowserStateComponent` (not exported). Rows and screens look the same.
- First version: `CustomFilePicker` (files, several files, folders, save locations) and
  `FilePickerPlugin` for icons and previews in its rows.
- `FileEntriesComponent` and `FileEntryComponent` take an optional `sizeLabel`, for
  pages that know what a folder weighs.
- `FilePlacesComponent` takes `names`; its `texts` is now optional.
- `LocalFileBrowserSource` reads the disk through `platform_io` (optional
  `files`, `host` and `background`, this platform's by default), so the
  package builds for the web. It throws `platform_io`'s `LocalFileException`
  where it threw `dart:io`'s `FileSystemException`.
