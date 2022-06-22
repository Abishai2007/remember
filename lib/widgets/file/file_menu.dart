import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

enum FileMenuAction { export, import }

class FileMenuButton extends StatelessWidget {
  const FileMenuButton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return PopupMenuButton<FileMenuAction>(
      icon: const Icon(Icons.more_vert_rounded),
      onSelected: (FileMenuAction action) => _do(ctx, action),
      itemBuilder: (BuildContext context) => <PopupMenuEntry<FileMenuAction>>[
          PopupMenuItem<FileMenuAction>(
            value: FileMenuAction.export,
            child: Text(L10n.of(ctx).t8('File.export')),
          ),
        PopupMenuItem<FileMenuAction>(
          value: FileMenuAction.import,
          child: Text(L10n.of(ctx).t8('File.import')),
        ),
      ],
    );
  }

  void _do(BuildContext ctx, FileMenuAction action) async {
    switch (action) {
      case FileMenuAction.export:
        // TODO: Handle this case.
        break;
      case FileMenuAction.import:
        // TODO: Handle this case.
        break;
    }
  }
}
