import 'dart:convert';
import 'dart:typed_data';

/// A macOS `.icns` holding a PNG per slot.
class IcnsFormat {
  const IcnsFormat(this.pngs);

  /// By size in pixels: every value of [slots].
  final Map<int, Uint8List> pngs;

  /// Each slot's type and its size in pixels (the `@2x` ones twice their
  /// points).
  static const slots = {
    'icp4': 16,
    'icp5': 32,
    'icp6': 64,
    'ic07': 128,
    'ic08': 256,
    'ic09': 512,
    'ic10': 1024,
    'ic11': 32,
    'ic12': 64,
    'ic13': 256,
    'ic14': 512,
  };

  static Set<int> get sizes => slots.values.toSet();

  Uint8List get bytes {
    final body = BytesBuilder(copy: false);

    for (final MapEntry(key: type, value: size) in slots.entries) {
      final png = pngs[size]!;

      body
        ..add(ascii.encode(type))
        ..add(_bigEndian(png.length + 8))
        ..add(png);
    }

    final content = body.takeBytes();

    return (BytesBuilder(copy: false)
          ..add(ascii.encode('icns'))
          ..add(_bigEndian(content.length + 8))
          ..add(content))
        .takeBytes();
  }

  static Uint8List _bigEndian(int value) =>
      (ByteData(4)..setUint32(0, value)).buffer.asUint8List();
}
