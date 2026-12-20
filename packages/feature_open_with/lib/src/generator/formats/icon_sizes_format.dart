import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../open_with_config_exception.dart';

/// One square PNG drawn again at each size asked for.
class IconSizesFormat {
  const IconSizesFormat(this.png, {required this.name});

  final Uint8List png;

  /// For the error, when the file isn't a PNG.
  final String name;

  Map<int, Uint8List> sized(Iterable<int> sizes) {
    final image = img.decodePng(png);

    if (image == null) {
      throw OpenWithConfigException('$name is not a PNG');
    }

    return {
      for (final size in sizes)
        size: img.encodePng(
          img.copyResize(
            image,
            width: size,
            height: size,
            interpolation: size < image.width
                ? img.Interpolation.average
                : img.Interpolation.cubic,
          ),
        ),
    };
  }
}
