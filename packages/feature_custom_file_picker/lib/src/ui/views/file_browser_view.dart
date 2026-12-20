import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/file_entry_entity.dart';
import '../../domain/entities/file_picker_mode_enum.dart';
import '../components/file_browser_state_component.dart';
import '../components/file_entries_component.dart';
import '../components/file_new_folder_component.dart';
import '../components/file_picker_footer_component.dart';
import '../components/file_picker_toolbar_component.dart';
import '../components/file_places_component.dart';
import '../controllers/file_browser_controller.dart';
import '../controllers/file_browser_store.dart';
import '../entities/file_picker_texts_entity.dart';

class FileBrowserView extends StatefulWidget {
  const FileBrowserView({
    super.key,
    required this.controller,
    required this.texts,
    required this.onPicked,
    required this.onCancel,
  });

  final FileBrowserController controller;
  final FilePickerTextsEntity texts;
  final ValueChanged<List<String>> onPicked;
  final VoidCallback onCancel;

  @override
  State<FileBrowserView> createState() => _FileBrowserViewState();
}

class _FileBrowserViewState extends State<FileBrowserView> {
  FileBrowserController get controller => widget.controller;

  FileBrowserStore get store => controller.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(controller.init());
      }
    });
  }

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  Future<void> _finishPicking(Future<List<String>?> picking) async {
    final pickedPaths = await picking;

    if (mounted && pickedPaths != null) {
      widget.onPicked(pickedPaths);
    }
  }

  void _confirmPicking() => unawaited(_finishPicking(controller.confirm()));

  void _selectEntry(FileEntryEntity fileEntry) {
    final keyboard = HardwareKeyboard.instance;

    controller.select(
      fileEntry,
      add: keyboard.isControlPressed || keyboard.isMetaPressed,
    );
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }

    final step = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown => 1,
      LogicalKeyboardKey.arrowUp => -1,
      _ => 0,
    };

    if (step == 0) {
      return KeyEventResult.ignored;
    }

    if (step < 0 && HardwareKeyboard.instance.isAltPressed) {
      unawaited(controller.up());

      return KeyEventResult.handled;
    }

    controller.move(step);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showSelected());

    return KeyEventResult.handled;
  }

  void _showSelected() {
    final selected = mounted ? store.selected.lastOrNull : null;

    if (selected == null) {
      return;
    }

    final rowKey = FileEntriesComponent.keyOf(selected) as GlobalObjectKey;

    if (rowKey.currentContext case final row?) {
      for (final policy in [
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ]) {
        unawaited(Scrollable.ensureVisible(row, alignmentPolicy: policy));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = widget.texts;
    final request = store.request;
    final mode = request.mode;
    final isSaving = mode == FilePickerModeEnum.save;

    return Focus(
      canRequestFocus: false,
      onKeyEvent: _onKey,
      child: ListenableBuilder(
        listenable: store,
        builder: (context, child) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 190,
                child: FilePlacesComponent(
                  places: store.places,
                  folder: store.folder,
                  texts: texts,
                  onOpen: controller.open,
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilePickerToolbarComponent(
                      folder: store.folder,
                      search: store.search,
                      searchFocused: isSaving == false,
                      hidden: store.hidden,
                      texts: texts,
                      onUp: controller.up,
                      onOpen: controller.open,
                      onSearch: controller.filter,
                      onSubmitted: _confirmPicking,
                      onToggleHidden: controller.toggleHidden,
                      onNewFolder: isSaving || mode == FilePickerModeEnum.folder
                          ? () => controller.nameFolder(on: true)
                          : null,
                    ),
                    if (store.namingFolder)
                      FileNewFolderComponent(
                        name: store.folderName,
                        failed: store.folderFailure != null,
                        texts: texts,
                        onCreate: controller.createFolder,
                        onCancel: () => controller.nameFolder(on: false),
                      ),
                    const Divider(height: 1),
                    Expanded(
                      child: FileBrowserStateComponent(
                        state: store.state,
                        texts: texts,
                        isSelected: store.isSelected,
                        plugins: controller.plugins,
                        scroll: store.scroll,
                        several: mode == FilePickerModeEnum.files,
                        onRetry: () => controller.open(store.folder),
                        onSelect: _selectEntry,
                        onToggle: (fileEntry) =>
                            controller.select(fileEntry, add: true),
                        onActivate: (fileEntry) => unawaited(
                          _finishPicking(controller.activate(fileEntry)),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    FilePickerFooterComponent(
                      types: request.types,
                      type: store.type,
                      replacing: store.replacing,
                      fileName: isSaving ? store.fileName : null,
                      confirmLabel:
                          request.confirmLabel ??
                          switch (mode) {
                            FilePickerModeEnum.file ||
                            FilePickerModeEnum.files => texts.open,
                            FilePickerModeEnum.folder => texts.selectFolder,
                            FilePickerModeEnum.save => texts.save,
                          },
                      canConfirm: () => controller.canConfirm,
                      texts: texts,
                      onType: controller.setType,
                      onNameChanged: controller.renamed,
                      onCancel: widget.onCancel,
                      onConfirm: _confirmPicking,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
