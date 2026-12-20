import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import 'file_path_part_component.dart';

class FilePathComponent extends StatelessWidget {
  const FilePathComponent({
    super.key,
    required this.folder,
    required this.onOpen,
  });

  final String folder;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final parts = p.split(folder);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      child: Row(
        children: [
          for (var i = 0; i < parts.length; i++)
            FilePathPartComponent(
              part: parts[i],
              isFirst: i == 0,
              onPressed: i == parts.length - 1
                  ? null
                  : () => onOpen(p.joinAll(parts.take(i + 1))),
            ),
        ],
      ),
    );
  }
}
