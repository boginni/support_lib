import 'dart:async';
import 'dart:convert';

/// A process still running, its [stdout] and [stderr] listened to once.
class StartedProcessEntity {
  const StartedProcessEntity({
    required this.stdout,
    required this.stderr,
    required this.stdin,
    required this.exitCode,
    required this.kill,
  });

  final Stream<List<int>> stdout;
  final Stream<List<int>> stderr;
  final StreamSink<List<int>> stdin;
  final Future<int> exitCode;

  /// Whether the signal could be sent.
  final bool Function() kill;

  Stream<String> get outputLines => stdout
      .transform(const Utf8Decoder(allowMalformed: true))
      .transform(const LineSplitter());

  Future<String> get errorText =>
      stderr.transform(const Utf8Decoder(allowMalformed: true)).join();
}
