import 'package:flutter/material.dart';

import '../../domain/entities/file_entry_entity.dart';
import '../plugins/file_picker_plugin.dart';
import 'file_entry_component.dart';

class FileEntriesComponent extends StatelessWidget {
  const FileEntriesComponent({
    super.key,
    required this.entries,
    required this.isSelected,
    required this.plugins,
    required this.scroll,
    required this.several,
    required this.onSelect,
    required this.onToggle,
    required this.onActivate,
    this.sizeLabel,
  });

  final List<FileEntryEntity> entries;
  final bool Function(FileEntryEntity entry) isSelected;
  final List<FilePickerPlugin> plugins;
  final ScrollController scroll;
  final bool several;
  final ValueChanged<FileEntryEntity> onSelect;
  final ValueChanged<FileEntryEntity> onToggle;
  final ValueChanged<FileEntryEntity> onActivate;

  /// The size each row shows, folders included, as [FileEntryComponent.sizeLabel].
  ///
  /// Without it, or where it gives null, files show their own size and
  /// folders none, as [FileEntryComponent] does.
  final String? Function(FileEntryEntity fileEntry)? sizeLabel;

  static Key keyOf(FileEntryEntity fileEntry) => GlobalObjectKey(fileEntry);

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: scroll,
      child: ListView.builder(
        controller: scroll,
        padding: const EdgeInsets.all(8),
        itemCount: entries.length,
        itemBuilder: (context, i) {
          final fileEntry = entries[i];

          return FileEntryComponent(
            key: keyOf(fileEntry),
            entry: fileEntry,
            selected: isSelected(fileEntry),
            icon: plugins
                .map((plugin) => plugin.icon(context, fileEntry))
                .nonNulls
                .firstOrNull,
            previews: [
              for (final plugin in plugins) ?plugin.preview(context, fileEntry),
            ],
            onSelect: () => onSelect(fileEntry),
            onActivate: () => onActivate(fileEntry),
            sizeLabel: sizeLabel?.call(fileEntry),
            onToggle: several ? () => onToggle(fileEntry) : null,
          );
        },
      ),
    );
  }
}
