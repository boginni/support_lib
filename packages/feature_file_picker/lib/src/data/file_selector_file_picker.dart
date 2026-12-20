import 'package:flutter/foundation.dart';
import 'package:file_selector/file_selector.dart';

import '../domain/contracts/file_picker.dart';
import '../domain/entities/file_type_group_entity.dart';
import '../domain/entities/picked_file_entity.dart';

class FileSelectorFilePicker implements FilePicker {
  const FileSelectorFilePicker();

  @override
  Future<PickedFileEntity?> pickFile({
    List<FileTypeGroupEntity> types = const [],
    String? initialDirectory,
    String? confirmLabel,
  }) async {
    final file = await openFile(
      acceptedTypeGroups: _typeGroups(types),
      initialDirectory: initialDirectory,
      confirmButtonText: confirmLabel,
    );

    return file == null ? null : _toPickedFile(file);
  }

  @override
  Future<List<PickedFileEntity>> pickFiles({
    List<FileTypeGroupEntity> types = const [],
    String? initialDirectory,
    String? confirmLabel,
  }) async {
    final files = await openFiles(
      acceptedTypeGroups: _typeGroups(types),
      initialDirectory: initialDirectory,
      confirmButtonText: confirmLabel,
    );

    return [for (final file in files) _toPickedFile(file)];
  }

  @override
  Future<String?> pickDirectory({
    String? initialDirectory,
    String? confirmLabel,
  }) => getDirectoryPath(
    initialDirectory: initialDirectory,
    confirmButtonText: confirmLabel,
    canCreateDirectories: true,
  );

  @override
  Future<String?> pickSaveLocation({
    List<FileTypeGroupEntity> types = const [],
    String? initialDirectory,
    String? suggestedName,
    String? confirmLabel,
  }) async {
    final location = await getSaveLocation(
      acceptedTypeGroups: _typeGroups(types),
      initialDirectory: initialDirectory,
      suggestedName: suggestedName,
      confirmButtonText: confirmLabel,
      canCreateDirectories: true,
    );

    return location?.path;
  }

  /// Builds an [XTypeGroup] for each [FileTypeGroupEntity].
  ///
  /// QUIRK: iOS filters by Apple's type identifiers alone, and an extension of
  /// no registered type (a SoundFont's, a score's) has none: there every file
  /// can be picked, and only the extension tells.
  static List<XTypeGroup> _typeGroups(List<FileTypeGroupEntity> types) => [
    for (final type in types)
      XTypeGroup(
        label: type.label,
        extensions: type.extensions,
        uniformTypeIdentifiers: defaultTargetPlatform == TargetPlatform.iOS
            ? const ['public.data']
            : null,
      ),
  ];

  static PickedFileEntity _toPickedFile(XFile file) =>
      PickedFileEntity(path: file.path, name: file.name);
}
