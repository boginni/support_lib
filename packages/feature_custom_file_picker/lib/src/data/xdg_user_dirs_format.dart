import '../domain/entities/file_place_kind_enum.dart';

/// The user-dirs.dirs format, which [parse] reads for the user's folders.
///
/// QUIRK: Linux names the user's folders there, in the user's language.
class XdgUserDirsFormat {
  const XdgUserDirsFormat();

  static const _kinds = {
    'DESKTOP': FilePlaceKindEnum.desktop,
    'DOCUMENTS': FilePlaceKindEnum.documents,
    'DOWNLOAD': FilePlaceKindEnum.downloads,
    'MUSIC': FilePlaceKindEnum.music,
    'PICTURES': FilePlaceKindEnum.pictures,
    'VIDEOS': FilePlaceKindEnum.videos,
  };

  static final _line = RegExp(
    r'^\s*XDG_(\w+)_DIR\s*=\s*"(.*)"',
    multiLine: true,
  );

  Map<FilePlaceKindEnum, String> parse(
    String text, {
    required String home,
  }) => {
    for (final match in _line.allMatches(text))
      ?_kinds[match[1]]: match[2]!.replaceFirst(r'$HOME', home),
  };
}
