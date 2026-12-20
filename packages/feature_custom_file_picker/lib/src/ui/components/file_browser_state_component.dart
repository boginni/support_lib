import 'package:flutter/material.dart';

import '../../domain/entities/file_entry_entity.dart';
import '../controllers/file_browser_store_state.dart';
import '../entities/file_picker_texts_entity.dart';
import '../plugins/file_picker_plugin.dart';
import 'file_entries_component.dart';
import 'file_list_message_component.dart';

class FileBrowserStateComponent extends StatelessWidget {
  const FileBrowserStateComponent({
    super.key,
    required this.state,
    required this.texts,
    required this.isSelected,
    required this.plugins,
    required this.scroll,
    required this.several,
    required this.onRetry,
    required this.onSelect,
    required this.onToggle,
    required this.onActivate,
  });

  final FileBrowserStoreState state;
  final FilePickerTextsEntity texts;
  final bool Function(FileEntryEntity fileEntry) isSelected;
  final List<FilePickerPlugin> plugins;
  final ScrollController scroll;
  final bool several;
  final VoidCallback onRetry;
  final ValueChanged<FileEntryEntity> onSelect;
  final ValueChanged<FileEntryEntity> onToggle;
  final ValueChanged<FileEntryEntity> onActivate;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      FileBrowserStoreInitialState() => const SizedBox.shrink(),
      FileBrowserStoreLoadingState() => const Center(
        child: CircularProgressIndicator(),
      ),
      FileBrowserStoreFailureState(:final error) => FileListMessageComponent(
        icon: Icons.error_outline,
        text: texts.couldNotOpenFolder,
        detail: '$error',
        action: TextButton(onPressed: onRetry, child: Text(texts.retry)),
      ),
      FileBrowserStoreEmptyState() => FileListMessageComponent(
        icon: Icons.folder_open_outlined,
        text: texts.empty,
      ),
      FileBrowserStoreSuccessState(shown: final shownEntries) =>
        FileEntriesComponent(
          entries: shownEntries,
          isSelected: isSelected,
          plugins: plugins,
          scroll: scroll,
          several: several,
          onSelect: onSelect,
          onToggle: onToggle,
          onActivate: onActivate,
        ),
    };
  }
}
