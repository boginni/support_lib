class OpenWithRegistrationException implements Exception {
  const OpenWithRegistrationException(this.message);

  final String message;

  @override
  String toString() => 'OpenWithRegistrationException: $message';
}
