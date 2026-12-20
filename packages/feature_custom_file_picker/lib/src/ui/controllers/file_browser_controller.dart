import 'dart:async';

import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:path/path.dart' as p;

import '../../domain/contracts/file_browser_source.dart';
import '../../domain/entities/file_entry_entity.dart';
import '../../domain/entities/file_picker_mode_enum.dart';
import '../../domain/entities/file_place_kind_enum.dart';
import '../../domain/file_entry_filter.dart';
import '../plugins/file_picker_plugin.dart';
import 'file_browser_store.dart';
import 'file_browser_store_state.dart';

class FileBrowserController {
  const FileBrowserController({
    required this.store,
    required this.source,
    this.plugins = const [],
  });

  final FileBrowserStore store;
  final FileBrowserSource source;
  final List<FilePickerPlugin> plugins;

  FilePickerModeEnum get _mode => store.request.mode;

  Future<void> init() async {
    final request = store.request;

    store.fileName.text = request.suggestedName ?? '';
    store.update(
      state: const FileBrowserStoreState.loading(),
      type: request.types.firstOrNull,
    );
    final places = await source.places();

    if (store.closed) {
      return;
    }

    store.update(places: places);
    final initialFolder = request.initialFolder;
    final home =
        places.where((s) => s.kind == FilePlaceKindEnum.home).firstOrNull ??
        places.firstOrNull;
    final isInitialFolderThere =
        initialFolder != null && await source.folderExists(initialFolder);

    if (store.isOpen) {
      await open(
        isInitialFolderThere
            ? initialFolder
            : home?.path ?? p.rootPrefix(p.current),
      );
    }
  }

  Future<void> open(String folder) async {
    store.search.clear();
    store.update(
      folder: folder,
      selected: const [],
      state: const FileBrowserStoreState.loading(),
      namingFolder: false,
      folderFailure: () => null,
      replacing: () => null,
    );
    final List<FileEntryEntity> entries;

    try {
      entries = await source.list(folder);
    } catch (e) {
      if (store.isOpen && store.folder == folder) {
        store.update(state: FileBrowserStoreState.failure(e));
      }

      return;
    }

    if (store.closed || store.folder != folder) {
      return;
    }

    _showEntries(entries);

    if (store.scroll.hasClients) {
      store.scroll.jumpTo(0);
    }

    await Future.wait([
      for (final plugin in plugins) plugin.folderShown(entries),
    ]);

    if (store.isOpen && store.folder == folder) {
      store.update();
    }
  }

  Future<void> up() async {
    final parent = p.dirname(store.folder);

    if (parent != store.folder) {
      await open(parent);
    }
  }

  void filter() => _refilterEntries();

  void setType(FileTypeGroupEntity type) {
    store.update(type: type);
    _refilterEntries();
  }

  void toggleHidden() {
    store.update(hidden: !store.hidden);
    _refilterEntries();
  }

  void select(FileEntryEntity fileEntry, {bool add = false}) {
    if (_mode == FilePickerModeEnum.save && fileEntry.isFolder == false) {
      store.fileName.text = fileEntry.name;
    }

    final isAddingToSelection =
        add && _mode == FilePickerModeEnum.files && fileEntry.isFolder == false;

    if (isAddingToSelection) {
      _toggleInSelection(fileEntry);

      return;
    }

    store.update(replacing: () => null, selected: [fileEntry]);
  }

  void move(int step) {
    final state = store.state;

    if (state is! FileBrowserStoreSuccessState) {
      return;
    }

    final shownEntries = state.shown;
    final lastSelected = store.selected.lastOrNull;
    final lastIndex = lastSelected == null
        ? -1
        : shownEntries.indexWhere((entry) => entry.path == lastSelected.path);
    final int nextIndex;

    if (lastIndex >= 0) {
      nextIndex = (lastIndex + step).clamp(0, shownEntries.length - 1);
    } else if (step > 0) {
      nextIndex = 0;
    } else {
      nextIndex = shownEntries.length - 1;
    }

    select(shownEntries[nextIndex]);
  }

  /// Opens [fileEntry] if it's a folder, else returns what [confirm] picks.
  ///
  /// It answers a double click or Enter; null keeps the picker open, as
  /// [confirm]'s does.
  Future<List<String>?> activate(FileEntryEntity fileEntry) async {
    if (fileEntry.isFolder) {
      await open(fileEntry.path);

      return null;
    }

    select(fileEntry);

    return confirm();
  }

  Future<List<String>?> confirm() async {
    final selected = store.selected;

    switch (_mode) {
      case FilePickerModeEnum.folder:
        return [selected.firstOrNull?.path ?? store.folder];
      case FilePickerModeEnum.file || FilePickerModeEnum.files:
        if (selected.isEmpty) {
          return null;
        }

        if (selected.first.isFolder) {
          await open(selected.first.path);

          return null;
        }

        return [for (final selectedEntry in selected) selectedEntry.path];
      case FilePickerModeEnum.save:
        return _saveFile();
    }
  }

  bool get canConfirm => switch (_mode) {
    FilePickerModeEnum.folder => store.folder.isNotEmpty,
    FilePickerModeEnum.file ||
    FilePickerModeEnum.files => store.selected.isNotEmpty,
    FilePickerModeEnum.save => store.fileName.text.trim().isNotEmpty,
  };

  void renamed() => store.update(replacing: () => null);

  void nameFolder({required bool on}) {
    store.folderName.clear();
    store.update(namingFolder: on, folderFailure: () => null);
  }

  Future<void> createFolder() async {
    final name = store.folderName.text.trim();

    if (name.isEmpty) {
      return;
    }

    final String created;

    try {
      created = await source.createFolder(store.folder, name);
    } catch (e) {
      if (store.isOpen) {
        store.update(folderFailure: () => e);
      }

      return;
    }

    if (store.isOpen) {
      await open(created);
    }
  }

  void close() {
    for (final plugin in plugins) {
      plugin.closed();
    }
  }

  Future<List<String>?> _saveFile() async {
    final name = store.fileName.text.trim();

    if (name.isEmpty) {
      return null;
    }

    final path = p.normalize(p.join(store.folder, name));

    if (await source.folderExists(path)) {
      if (store.isOpen) {
        store.fileName.clear();
        await open(path);
      }

      return null;
    }

    final isUnconfirmedOverwrite =
        store.replacing != path && await source.exists(path);

    if (isUnconfirmedOverwrite) {
      if (store.isOpen) {
        store.update(replacing: () => path);
      }

      return null;
    }

    return [path];
  }

  void _toggleInSelection(FileEntryEntity fileEntry) {
    final List<FileEntryEntity> selection;

    if (store.isSelected(fileEntry)) {
      selection = store.selected
          .where((selectedEntry) => selectedEntry.path != fileEntry.path)
          .toList();
    } else {
      selection = [
        ...store.selected.where(
          (selectedEntry) => selectedEntry.isFolder == false,
        ),
        fileEntry,
      ];
    }

    store.update(replacing: () => null, selected: selection);
  }

  void _refilterEntries() {
    if (store.state case FileBrowserStoreListedState(:final entries)) {
      _showEntries(entries);
    }
  }

  void _showEntries(List<FileEntryEntity> entries) {
    final shownEntries = FileEntryFilter.apply(
      entries,
      type: store.type,
      search: store.search.text,
      hidden: store.hidden,
      foldersOnly: _mode == FilePickerModeEnum.folder,
    );
    final paths = {for (final shownEntry in shownEntries) shownEntry.path};
    final stillShownSelection = store.selected
        .where((selectedEntry) => paths.contains(selectedEntry.path))
        .toList();

    store.update(
      selected: stillShownSelection,
      state: shownEntries.isEmpty
          ? FileBrowserStoreState.empty(entries: entries)
          : FileBrowserStoreState.success(
              entries: entries,
              shown: shownEntries,
            ),
    );
  }
}
