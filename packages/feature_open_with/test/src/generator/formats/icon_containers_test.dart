import 'dart:typed_data';

import 'package:feature_open_with/src/generator/formats/icns_format.dart';
import 'package:feature_open_with/src/generator/formats/ico_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Uint8List png(int size) => Uint8List.fromList(List.filled(size, size % 256));

  test('given a PNG per size '
      'when an .ico is made '
      'then its directory lists each, 256 written as 0', () {
    final bytes = IcoFormat({16: png(16), 256: png(256)}).bytes;
    final data = ByteData.sublistView(bytes);

    expect(data.getUint16(2, Endian.little), 1);
    expect(data.getUint16(4, Endian.little), 2);
    expect(data.getUint8(6), 16);
    expect(data.getUint8(22), 0);
    expect(data.getUint32(14, Endian.little), 16);
    expect(data.getUint32(18, Endian.little), 6 + 32);
    expect(bytes.length, 6 + 32 + 16 + 256);
  });

  test('given a PNG per size '
      'when an .icns is made '
      'then it is every slot, its length in its header', () {
    final bytes = IcnsFormat({
      for (final size in IcnsFormat.sizes) size: png(size),
    }).bytes;
    final data = ByteData.sublistView(bytes);

    expect(String.fromCharCodes(bytes.sublist(0, 4)), 'icns');
    expect(data.getUint32(4), bytes.length);
    expect(String.fromCharCodes(bytes.sublist(8, 12)), 'icp4');
    expect(data.getUint32(12), 16 + 8);
  });
}
