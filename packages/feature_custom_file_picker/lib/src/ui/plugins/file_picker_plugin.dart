import 'package:flutter/widgets.dart';

import '../../domain/entities/file_entry_entity.dart';

/// A feature's additions to the picker's rows: an [icon] and a [preview].
///
/// The first plugin with an [icon] for an entry gives it; every plugin with a
/// [preview] adds it.
abstract class FilePickerPlugin {
  const FilePickerPlugin();

  /// Reads what takes time to know about a shown folder's [entries].
  ///
  /// It is called with all that a folder holds each time one is shown. The
  /// rows are already on screen, and are drawn again when it completes, so
  /// that [icon] and [preview] answer at once.
  Future<void> folderShown(List<FileEntryEntity> entries) async {}

  Widget? icon(BuildContext context, FileEntryEntity entry) => null;

  Widget? preview(BuildContext context, FileEntryEntity entry) => null;

  void closed() {}
}
