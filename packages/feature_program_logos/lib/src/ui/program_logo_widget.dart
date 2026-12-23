import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ProgramLogoWidget extends StatelessWidget {
  const ProgramLogoWidget({
    super.key,
    required this.logoAsset,
    required this.fallback,
    this.size = 24,
  });

  final String? logoAsset;

  final Widget fallback;

  final double size;

  @override
  Widget build(BuildContext context) {
    final logoAsset = this.logoAsset;

    return SizedBox.square(
      dimension: size,
      child: logoAsset == null
          ? fallback
          : SvgPicture.asset(
              logoAsset,
              width: size,
              height: size,
              errorBuilder: (context, error, stackTrace) {
                return fallback;
              },
            ),
    );
  }
}
