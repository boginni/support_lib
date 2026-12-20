import 'dart:typed_data';

/// A Windows `.ico` holding a PNG per size (read by Windows Vista and later).
class IcoFormat {
  const IcoFormat(this.pngs);

  /// By size in pixels, 256 at most.
  final Map<int, Uint8List> pngs;

  static const sizes = [16, 24, 32, 48, 64, 128, 256];

  Uint8List get bytes {
    final entries = pngs.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final header = ByteData(6 + 16 * entries.length)
      ..setUint16(0, 0, Endian.little)
      ..setUint16(2, 1, Endian.little)
      ..setUint16(4, entries.length, Endian.little);
    var offset = header.lengthInBytes;

    for (final (index, entry) in entries.indexed) {
      final at = 6 + 16 * index;
      final side = entry.key >= 256 ? 0 : entry.key;

      header
        ..setUint8(at, side)
        ..setUint8(at + 1, side)
        ..setUint8(at + 2, 0)
        ..setUint8(at + 3, 0)
        ..setUint16(at + 4, 1, Endian.little)
        ..setUint16(at + 6, 32, Endian.little)
        ..setUint32(at + 8, entry.value.length, Endian.little)
        ..setUint32(at + 12, offset, Endian.little);
      offset += entry.value.length;
    }

    return (BytesBuilder(copy: false)
          ..add(header.buffer.asUint8List())
          ..add([for (final entry in entries) ...entry.value]))
        .takeBytes();
  }
}
