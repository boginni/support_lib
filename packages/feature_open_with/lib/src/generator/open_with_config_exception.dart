class OpenWithConfigException implements Exception {
  const OpenWithConfigException(this.message);

  final String message;

  @override
  String toString() => message;
}
