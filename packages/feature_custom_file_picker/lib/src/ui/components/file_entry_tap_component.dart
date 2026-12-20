import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// A tap area: [onSelect] on a tap, [onActivate] on a double one.
///
/// QUIRK: it tells a double click without holding the first tap back, as
/// [GestureDetector.onDoubleTap] does.
class FileEntryTapComponent extends StatelessWidget {
  const FileEntryTapComponent({
    super.key,
    required this.onSelect,
    required this.onActivate,
    required this.child,
  });

  final VoidCallback onSelect;
  final VoidCallback onActivate;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      gestures: {
        SerialTapGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<SerialTapGestureRecognizer>(
              SerialTapGestureRecognizer.new,
              (recognizer) =>
                  recognizer.onSerialTapUp = (tap) =>
                      tap.count == 2 ? onActivate() : onSelect(),
            ),
      },
      child: MouseRegion(cursor: SystemMouseCursors.click, child: child),
    );
  }
}
