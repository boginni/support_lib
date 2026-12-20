import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:flutter/widgets.dart';

import '../../domain/entities/file_entry_entity.dart';
import '../../domain/entities/file_picker_request_entity.dart';
import '../../domain/entities/file_place_entity.dart';
import 'file_browser_store_state.dart';

class FileBrowserStore extends ChangeNotifier {
  FileBrowserStore(this.request);

  final FilePickerRequestEntity request;

  final search = TextEditingController();
  final fileName = TextEditingController();
  final folderName = TextEditingController();
  final scroll = ScrollController();

  FileBrowserStoreState _state = const FileBrowserStoreState.initial();
  String _folder = '';
  List<FilePlaceEntity> _places = const [];
  List<FileEntryEntity> _selected = const [];
  FileTypeGroupEntity? _type;
  bool _hidden = false;
  bool _namingFolder = false;
  Object? _folderFailure;
  String? _replacing;
  bool _closed = false;

  FileBrowserStoreState get state => _state;

  String get folder => _folder;

  List<FilePlaceEntity> get places => _places;

  List<FileEntryEntity> get selected => _selected;

  FileTypeGroupEntity? get type => _type;

  bool get hidden => _hidden;

  bool get namingFolder => _namingFolder;

  Object? get folderFailure => _folderFailure;

  /// The path a save would overwrite, awaiting confirmation until [update] clears it.
  String? get replacing => _replacing;

  /// Whether [dispose] ran, the picker gone while something slow went on.
  bool get closed => _closed;

  /// Whether the picker is still on screen, the opposite of [closed].
  bool get isOpen => _closed == false;

  bool isSelected(FileEntryEntity fileEntry) =>
      _selected.any((s) => s.path == fileEntry.path);

  void update({
    FileBrowserStoreState? state,
    String? folder,
    List<FilePlaceEntity>? places,
    List<FileEntryEntity>? selected,
    FileTypeGroupEntity? type,
    bool? hidden,
    bool? namingFolder,
    Object? Function()? folderFailure,
    String? Function()? replacing,
  }) {
    _state = state ?? _state;
    _folder = folder ?? _folder;
    _places = places ?? _places;
    _selected = selected ?? _selected;
    _type = type ?? _type;
    _hidden = hidden ?? _hidden;
    _namingFolder = namingFolder ?? _namingFolder;
    _folderFailure = folderFailure == null ? _folderFailure : folderFailure();
    _replacing = replacing == null ? _replacing : replacing();
    notifyListeners();
  }

  @override
  void dispose() {
    _closed = true;
    search.dispose();
    fileName.dispose();
    folderName.dispose();
    scroll.dispose();
    super.dispose();
  }
}
