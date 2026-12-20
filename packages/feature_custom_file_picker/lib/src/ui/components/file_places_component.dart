import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../../domain/entities/file_place_entity.dart';
import '../../domain/entities/file_place_kind_enum.dart';
import '../entities/file_picker_texts_entity.dart';

class FilePlacesComponent extends StatelessWidget {
  const FilePlacesComponent({
    super.key,
    required this.places,
    required this.folder,
    required this.onOpen,
    this.texts,
    this.names = const {},
  });

  final List<FilePlaceEntity> places;
  final String folder;
  final FilePickerTextsEntity? texts;

  /// The [places]' names, for a page that shows them without [texts].
  final Map<FilePlaceKindEnum, String> names;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          for (final place in places)
            ListTile(
              dense: true,
              visualDensity: VisualDensity.compact,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              selected: place.path == folder,
              selectedTileColor: Theme.of(
                context,
              ).colorScheme.secondaryContainer,
              leading: Icon(_placeIcon(place.kind), size: 20),
              title: Text(
                names[place.kind] ??
                    texts?.places[place.kind] ??
                    _folderName(place.path),
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => onOpen(place.path),
            ),
        ],
      ),
    );
  }

  static String _folderName(String path) {
    final name = p.basename(path);

    return name.isEmpty ? path : name;
  }

  static IconData _placeIcon(FilePlaceKindEnum kind) => switch (kind) {
    FilePlaceKindEnum.home => Icons.home_outlined,
    FilePlaceKindEnum.desktop => Icons.desktop_windows_outlined,
    FilePlaceKindEnum.documents => Icons.description_outlined,
    FilePlaceKindEnum.downloads => Icons.download_outlined,
    FilePlaceKindEnum.music => Icons.music_note_outlined,
    FilePlaceKindEnum.pictures => Icons.image_outlined,
    FilePlaceKindEnum.videos => Icons.movie_outlined,
    FilePlaceKindEnum.device => Icons.storage_outlined,
  };
}
