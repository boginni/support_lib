import '../../domain/entities/file_place_kind_enum.dart';

class FilePickerTextsEntity {
  const FilePickerTextsEntity({
    required this.places,
    required this.open,
    required this.save,
    required this.selectFolder,
    required this.cancel,
    required this.search,
    required this.up,
    required this.hiddenFiles,
    required this.newFolder,
    required this.folderName,
    required this.create,
    required this.couldNotCreateFolder,
    required this.fileName,
    required this.replace,
    required this.alreadyExists,
    required this.empty,
    required this.couldNotOpenFolder,
    required this.retry,
  });

  /// The usual folders' names by [FilePlaceKindEnum]; devices go by their own.
  final Map<FilePlaceKindEnum, String> places;
  final String open;
  final String save;
  final String selectFolder;
  final String cancel;
  final String search;
  final String up;
  final String hiddenFiles;
  final String newFolder;
  final String folderName;
  final String create;
  final String couldNotCreateFolder;
  final String fileName;
  final String replace;
  final String Function(String name) alreadyExists;
  final String empty;
  final String couldNotOpenFolder;
  final String retry;
}
