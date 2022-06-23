import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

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
        _writeCsv();
        break;
      case FileMenuAction.import:
        // TODO: Handle this case.
        break;
    }
  }

  void _writeCsv() async {
    writeFile();
    final result = await readFile();
    MessageService().info(result);
    shareFile();
  }

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();

    return directory.path;
  }

  Future<File> get _localFile async {
    final path = await _localPath;
    return File('$path/remember_me.txt');
  }

  Future<File> writeFile() async {
    final file = await _localFile;

    // Write the file
    return file.writeAsString('content');
  }

  Future<String> readFile() async {
    final file = await _localFile;

    // Read the file
    final contents = await file.readAsString();

    return contents;
  }


  void shareFile() async {
    final path = await _localPath;
    Share.shareFiles(['$path/remember_me.txt']);
  }
}
