import 'package:flutter/material.dart';

import '../../domain/entities/file_entry_entity.dart';
import 'file_entry_tap_component.dart';

class FileEntryComponent extends StatelessWidget {
  const FileEntryComponent({
    super.key,
    required this.entry,
    required this.selected,
    required this.icon,
    required this.previews,
    required this.onSelect,
    required this.onActivate,
    this.onToggle,
    this.sizeLabel,
  });

  final FileEntryEntity entry;
  final bool selected;
  final Widget? icon;
  final List<Widget> previews;
  final VoidCallback onSelect;
  final VoidCallback onActivate;

  /// The toggle of [entry]'s checkbox, only where several files are picked.
  final VoidCallback? onToggle;

  /// The text that replaces [entry]'s own size, and gives a folder one.
  final String? sizeLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final modified = entry.modified;
    final faint = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final sizeText =
        sizeLabel ?? (entry.isFolder ? null : _formatSize(entry.size));
    final onFileToggle = entry.isFolder ? null : onToggle;
    final usualIcon = Icon(
      entry.isFolder ? Icons.folder : Icons.insert_drive_file_outlined,
      color: entry.isFolder
          ? theme.colorScheme.primary
          : theme.colorScheme.onSurfaceVariant,
    );

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected
            ? theme.colorScheme.secondaryContainer
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: FileEntryTapComponent(
                    onSelect: onSelect,
                    onActivate: onActivate,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Row(
                        spacing: 12,
                        children: [
                          SizedBox.square(
                            dimension: 24,
                            child: icon ?? usualIcon,
                          ),
                          Expanded(
                            child: Text(
                              entry.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (sizeText != null) Text(sizeText, style: faint),
                          if (modified != null)
                            SizedBox(
                              width: 88,
                              child: Text(
                                MaterialLocalizations.of(
                                  context,
                                ).formatCompactDate(modified),
                                textAlign: TextAlign.end,
                                style: faint,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (onFileToggle != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: SizedBox.square(
                      dimension: 24,
                      child: Checkbox(
                        value: selected,
                        onChanged: (_) => onFileToggle(),
                      ),
                    ),
                  ),
              ],
            ),

            for (final preview in previews)
              Padding(
                padding: const EdgeInsets.only(left: 40, right: 12, bottom: 4),
                child: preview,
              ),
          ],
        ),
      ),
    );
  }

  static String _formatSize(int bytes) {
    if (bytes < 1000) {
      return '$bytes B';
    }

    var size = bytes / 1000;

    for (final unit in ['kB', 'MB']) {
      if (size < 1000) {
        return '${size.toStringAsFixed(size < 10 ? 1 : 0)} $unit';
      }

      size /= 1000;
    }

    return '${size.toStringAsFixed(1)} GB';
  }
}
