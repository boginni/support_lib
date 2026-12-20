import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../entities/file_picker_texts_entity.dart';

class FilePickerFooterComponent extends StatelessWidget {
  const FilePickerFooterComponent({
    super.key,
    required this.types,
    required this.type,
    required this.replacing,
    required this.confirmLabel,
    required this.canConfirm,
    required this.texts,
    required this.onType,
    required this.onNameChanged,
    required this.onCancel,
    required this.onConfirm,
    this.fileName,
  });

  final List<FileTypeGroupEntity> types;
  final FileTypeGroupEntity? type;
  final String? replacing;
  final String confirmLabel;
  final bool Function() canConfirm;
  final FilePickerTextsEntity texts;
  final ValueChanged<FileTypeGroupEntity> onType;
  final VoidCallback onNameChanged;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  /// The [TextField]'s controller for the file's name, only when saving.
  final TextEditingController? fileName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fileNameController = fileName;
    final replacingPath = replacing;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (fileNameController != null)
            TextField(
              controller: fileNameController,
              autofocus: true,
              onChanged: (_) => onNameChanged(),
              onSubmitted: (_) => onConfirm(),
              decoration: InputDecoration(
                isDense: true,
                border: const OutlineInputBorder(),
                labelText: texts.fileName,
              ),
            ),
          if (replacingPath != null)
            Text(
              texts.alreadyExists(p.basename(replacingPath)),
              style: TextStyle(color: theme.colorScheme.error),
            ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: types.length > 1
                      ? DropdownButton<FileTypeGroupEntity>(
                          isDense: true,
                          value: type,
                          onChanged: (selectedType) => selectedType == null
                              ? null
                              : onType(selectedType),
                          items: [
                            for (final typeGroup in types)
                              DropdownMenuItem(
                                value: typeGroup,
                                child: Text(typeGroup.label),
                              ),
                          ],
                        )
                      : Text(
                          type?.label ?? '',
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                ),
              ),
              TextButton(onPressed: onCancel, child: Text(texts.cancel)),
              FilledButton(
                onPressed: canConfirm() ? onConfirm : null,
                child: Text(
                  replacingPath == null ? confirmLabel : texts.replace,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
