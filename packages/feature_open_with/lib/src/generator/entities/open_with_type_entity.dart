import 'mime_type_entity.dart';

class OpenWithTypeEntity {
  const OpenWithTypeEntity({
    required this.id,
    required this.name,
    required this.extensions,
    required this.mimeTypes,
    required this.progId,
    this.icon,
    this.isDefault = false,
  });

  /// Names the icon everywhere: `<id>.icns`, `<id>.ico`, `<app_id>-<id>`.
  final String id;
  final String name;

  /// Without the dot.
  final List<String> extensions;
  final List<MimeTypeEntity> mimeTypes;

  /// The Windows ProgID's last part.
  final String progId;

  /// A square PNG, 512 px or more, relative to the project.
  final String? icon;

  /// Opened by a double click: the app becomes the type's default where the
  /// user hasn't picked another program. Otherwise only offered.
  final bool isDefault;
}
