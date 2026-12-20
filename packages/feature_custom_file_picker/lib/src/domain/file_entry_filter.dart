import 'package:feature_file_picker/feature_file_picker.dart';

import 'entities/file_entry_entity.dart';

abstract final class FileEntryFilter {
  static List<FileEntryEntity> apply(
    List<FileEntryEntity> entries, {
    FileTypeGroupEntity? type,
    String search = '',
    bool hidden = false,
    bool foldersOnly = false,
  }) {
    final searchText = search.trim().toLowerCase();
    final extensions = {
      for (final extension in type?.extensions ?? const <String>[])
        extension.toLowerCase(),
    };

    bool isWanted(FileEntryEntity fileEntry) {
      final isVisible = hidden || fileEntry.isHidden == false;
      final isAllowedKind = fileEntry.isFolder || foldersOnly == false;
      final hasWantedType =
          fileEntry.isFolder ||
          extensions.isEmpty ||
          extensions.contains(fileEntry.extension);
      final isMatchingSearch = fileEntry.name.toLowerCase().contains(
        searchText,
      );

      return isVisible && isAllowedKind && hasWantedType && isMatchingSearch;
    }

    return entries.where(isWanted).toList()..sort(_compareEntries);
  }

  static int _compareEntries(
    FileEntryEntity firstEntry,
    FileEntryEntity secondEntry,
  ) {
    if (firstEntry.isFolder != secondEntry.isFolder) {
      return firstEntry.isFolder ? -1 : 1;
    }

    final byName = _compareNaturally(
      firstEntry.name.toLowerCase(),
      secondEntry.name.toLowerCase(),
    );

    return byName != 0 ? byName : firstEntry.name.compareTo(secondEntry.name);
  }

  static final _parts = RegExp(r'\d+|\D+');

  /// Compares [firstName] and [secondName] so `Song 2` comes before `Song 10`.
  static int _compareNaturally(String firstName, String secondName) {
    final firstParts = _parts.allMatches(firstName).map((m) => m[0]!).toList();
    final secondParts = _parts
        .allMatches(secondName)
        .map((m) => m[0]!)
        .toList();

    for (var i = 0; i < firstParts.length && i < secondParts.length; i++) {
      final firstNumber = BigInt.tryParse(firstParts[i]);
      final secondNumber = BigInt.tryParse(secondParts[i]);
      final order = firstNumber != null && secondNumber != null
          ? firstNumber.compareTo(secondNumber)
          : firstParts[i].compareTo(secondParts[i]);

      if (order != 0) {
        return order;
      }
    }

    return firstParts.length.compareTo(secondParts.length);
  }
}
