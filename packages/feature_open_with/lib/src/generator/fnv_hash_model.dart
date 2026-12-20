/// FNV-1a, 64 bits, as 16 hex digits: the same bytes always give the same
/// text, on any run.
class FnvHashModel {
  const FnvHashModel(this.bytes);

  final Iterable<int> bytes;

  String get hex {
    var hash = -0x340d631b7bdddcdb;

    for (final byte in bytes) {
      hash = (hash ^ (byte & 0xFF)) * 0x100000001b3;
    }

    return ((hash >> 32) & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0') +
        (hash & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0');
  }
}
