/// A [path] handled from its text alone, without a file system.
class PathTextModel {
  const PathTextModel(this.path);

  final String path;

  String get parent {
    final end = path.lastIndexOf(RegExp(r'[/\\]'));

    return end <= 0 ? path.substring(0, end + 1) : path.substring(0, end);
  }

  String joined(String name) =>
      path.endsWith('/') ? '$path$name' : '$path/$name';
}
