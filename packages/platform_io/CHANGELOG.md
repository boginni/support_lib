## Unreleased

- `FileSystemDatasource.copyFile` and `rename` name their parameters
  `sourcePath` and `targetPath` (were `from` and `to`). They are positional, so
  callers don't change; an implementation that kept `from`/`to` gets
  `avoid_renaming_method_parameters` if it has that lint.
- Doc comments rewritten for `doc_comment_shape`; nothing else changed.

## 0.1.0

- `HostPlatformDatasource`, `FileSystemDatasource`, `ProcessDatasource` and
  `BackgroundWorkDatasource`, each with `forThisPlatform()`: `dart:io` and
  `dart:isolate` on native, the browser on the web, nothing elsewhere.
- `LocalFileException` and `LocalProcessException` in place of `dart:io`'s
  `FileSystemException` and `ProcessException`.
