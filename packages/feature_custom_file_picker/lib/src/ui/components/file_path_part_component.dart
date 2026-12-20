import 'package:flutter/material.dart';

class FilePathPartComponent extends StatelessWidget {
  const FilePathPartComponent({
    super.key,
    required this.part,
    required this.isFirst,
    required this.onPressed,
  });

  final String part;
  final bool isFirst;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isFirst == false) const Icon(Icons.chevron_right, size: 16),
        TextButton(
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 36),
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          onPressed: onPressed,
          child: Text(part),
        ),
      ],
    );
  }
}
