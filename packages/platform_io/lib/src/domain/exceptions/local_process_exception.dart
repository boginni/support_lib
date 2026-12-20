class LocalProcessException implements Exception {
  const LocalProcessException(
    this.command,
    this.arguments,
    this.message,
    this.exitCode,
  );

  final String command;
  final List<String> arguments;
  final String message;

  /// The [command]'s exit code, or 0 when it could not be started.
  final int exitCode;

  @override
  String toString() =>
      'LocalProcessException: $command ${arguments.join(' ')}: $message '
      '(exit code $exitCode)';
}
