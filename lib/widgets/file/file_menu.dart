import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/file/file_cubit.dart';
import 'package:repository/repository.dart';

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
        final tabState = BlocProvider.of<TabBloc>(ctx).state;
        final bloc = OrderedVersesBloc.from(ctx, tabState);
        final verses = (bloc.state as OrderSuccess).verses;
        inject.get<FileCubit>().writeCsv(verses);
        break;

      case FileMenuAction.import:
        final tagsRepository = RepositoryProvider.of<TagsRepository>(ctx);
        final tagsBloc = BlocProvider.of<TagsBloc>(ctx);
        final versesBloc = BlocProvider.of<VersesBloc>(ctx);
        final newTags = <TagEntity>[];
        final verses = await inject.get<FileCubit>().readCsv(newTags);
        if (newTags.isNotEmpty) {
          await tagsRepository.createList(newTags);
          tagsBloc.add(EntitiesAdded<TagEntity>(newTags, persist: false));
        }
        versesBloc.add(EntitiesAdded<VerseEntity>(verses));
        MessageService().info('${verses.length} read from file.');
        break;
    }
  }

}
