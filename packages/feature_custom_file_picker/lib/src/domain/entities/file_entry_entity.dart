class FileEntryEntity {
  const FileEntryEntity({
    required this.path,
    required this.name,
    required this.isFolder,
    this.size = 0,
    this.modified,
  });

  final String path;
  final String name;
  final bool isFolder;
  final int size;
  final DateTime? modified;

  bool get isHidden => name.startsWith('.');

  String get extension {
    final hasExtension = isFolder == false && name.contains('.');

    return hasExtension ? name.split('.').last.toLowerCase() : '';
  }

  @override
  bool operator ==(Object other) =>
      other is FileEntryEntity &&
      other.path == path &&
      other.name == name &&
      other.isFolder == isFolder &&
      other.size == size &&
      other.modified == modified;

  @override
  int get hashCode => Object.hash(path, name, isFolder, size, modified);
}
