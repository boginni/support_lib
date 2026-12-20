import '../domain/entities/opened_path_entity.dart';
import '../domain/entities/opened_path_kind_enum.dart';

/// A path as the runners send it: `{'path': String, 'folder': bool}`.
class OpenedPathModel {
  const OpenedPathModel(this.value);

  final Object? value;

  OpenedPathEntity get entity {
    final map = value! as Map<Object?, Object?>;

    return OpenedPathEntity(
      path: map['path']! as String,
      kind: map['folder'] == true
          ? OpenedPathKindEnum.folder
          : OpenedPathKindEnum.file,
    );
  }

  static List<OpenedPathEntity> listOf(Object? values) => [
    for (final runnerPath in (values as List<Object?>?) ?? const [])
      OpenedPathModel(runnerPath).entity,
  ];
}
