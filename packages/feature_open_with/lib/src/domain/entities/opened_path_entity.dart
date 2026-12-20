import 'opened_path_kind_enum.dart';

class OpenedPathEntity {
  const OpenedPathEntity({required this.path, required this.kind});

  final String path;
  final OpenedPathKindEnum kind;

  bool get isFolder => kind == OpenedPathKindEnum.folder;

  @override
  bool operator ==(Object other) =>
      other is OpenedPathEntity && other.path == path && other.kind == kind;

  @override
  int get hashCode => Object.hash(path, kind);

  @override
  String toString() => 'OpenedPathEntity($path, ${kind.name})';
}
