/// A MIME type a file type is given on Linux. With only [type], one the
/// system already knows: the app is offered for it. With a [comment] or
/// [globs] too, it is defined (or, for a known one, given the type's icon) in
/// the app's shared-mime-info package.
class MimeTypeEntity {
  const MimeTypeEntity({
    required this.type,
    this.comment,
    this.subClassOf,
    this.globs = const [],
    this.rootXml = const [],
  });

  final String type;
  final String? comment;
  final String? subClassOf;
  final List<String> globs;

  /// The root elements that make an XML file this type.
  final List<String> rootXml;

  bool get isDefined => comment != null || globs.isNotEmpty;
}
