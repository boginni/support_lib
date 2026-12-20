import 'package:flutter/material.dart';

import '../entities/file_picker_texts_entity.dart';
import 'file_path_component.dart';

class FilePickerToolbarComponent extends StatelessWidget {
  const FilePickerToolbarComponent({
    super.key,
    required this.folder,
    required this.search,
    required this.searchFocused,
    required this.hidden,
    required this.texts,
    required this.onUp,
    required this.onOpen,
    required this.onSearch,
    required this.onSubmitted,
    required this.onToggleHidden,
    this.onNewFolder,
  });

  final String folder;
  final TextEditingController search;
  final bool searchFocused;
  final bool hidden;
  final FilePickerTextsEntity texts;
  final VoidCallback onUp;
  final ValueChanged<String> onOpen;
  final VoidCallback onSearch;
  final VoidCallback onSubmitted;
  final VoidCallback onToggleHidden;

  /// The call behind the new-folder [IconButton], when picking a folder or saving.
  final VoidCallback? onNewFolder;

  @override
  Widget build(BuildContext context) {
    final onNewFolderPressed = onNewFolder;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
      child: Row(
        spacing: 4,
        children: [
          IconButton(
            tooltip: texts.up,
            onPressed: onUp,
            icon: const Icon(Icons.arrow_upward, size: 20),
          ),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilePathComponent(folder: folder, onOpen: onOpen),
            ),
          ),
          SizedBox(
            width: 200,
            child: TextField(
              controller: search,
              autofocus: searchFocused,
              onChanged: (_) => onSearch(),
              onSubmitted: (_) => onSubmitted(),
              decoration: InputDecoration(
                isDense: true,
                border: const OutlineInputBorder(),
                hintText: texts.search,
                prefixIcon: const Icon(Icons.search, size: 18),
              ),
            ),
          ),
          IconButton(
            tooltip: texts.hiddenFiles,
            isSelected: hidden,
            onPressed: onToggleHidden,
            icon: const Icon(Icons.visibility_off_outlined, size: 20),
            selectedIcon: const Icon(Icons.visibility_outlined, size: 20),
          ),
          if (onNewFolderPressed != null)
            IconButton(
              tooltip: texts.newFolder,
              onPressed: onNewFolderPressed,
              icon: const Icon(Icons.create_new_folder_outlined, size: 20),
            ),
        ],
      ),
    );
  }
}
