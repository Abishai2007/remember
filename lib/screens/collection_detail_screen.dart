import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/routers/routers.dart';
import 'package:remem_me/utils/build_context.dart';
import 'package:remem_me/utils/const.dart';
import 'package:remem_me/widgets/collection/collection.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:repository_core/repository_core.dart';
import 'package:share_plus/share_plus.dart';

typedef OnImportCallback = Function(List<VerseEntity> verses);

class CollectionDetailScreen extends StatelessWidget {
  final OnImportCallback onImport;

  const CollectionDetailScreen({Key? key, required this.onImport})
      : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<CollectionDetailBloc, CollectionDetailState>(
        builder: (BuildContext ctx, CollectionDetailState state) {
      return state is CollectionDetailLoadSuccess
          ? Scaffold(
              appBar: AppBar(
                title: Text(state.collection.name),
                actions: [
                  IconButton(
                      tooltip: L10n.of(ctx)!.t8('Verses.import'),
                      icon: Icon(Icons.download_rounded),
                      onPressed: () {
                        _import(ctx, state);
                      }),
                  IconButton(
                      tooltip: L10n.of(ctx)!.t8('Collection.share'),
                      icon: Icon(Icons.share_rounded),
                      onPressed: () {
                        _share(ctx, state);
                      }),
                ],
              ),
              body: Stack(children: [
                LayoutBuilder(
                    builder: (BuildContext ctx, BoxConstraints constraints) {
                  return Column(children: [
                    Container(
                        constraints: BoxConstraints(
                            maxHeight: constraints.maxHeight / 2),
                        child: Card(
                            child: Scrollbar(
                                child: SingleChildScrollView(
                                    child:
                                        CollectionContent(state.collection))))),
                    Expanded(
                        child: VersesList(
                            verses: state.collection.verses,
                            createTile: (verse) => DefaultVerseTile(verse)))
                  ]);
                }),
                if (state.isUpdating) LoadingIndicator(),
              ]))
          : LoadingIndicator();
    });
  }

  void _import(
      BuildContext ctx, CollectionDetailLoadSuccess collectionState) async {
    final account = currentAccount(ctx);
    if (account != null) {
      BlocProvider.of<NavigationCubit>(ctx).go(HomePath());
      final tag =
          TagEntity(collectionState.collection.label, account: account.id);
      BlocProvider.of<TagsBloc>(ctx)
          .add(EntitiesAdded<TagEntity>([tag], persist: false));
      await RepositoryProvider.of<TagsRepository>(ctx).create(tag);
      BlocProvider.of<VersesBloc>(ctx)
          .add(EntitiesAdded(collectionState.collection.verses
              .map((verse) => verse.copyWith(
                    account: account.id,
                    tags: {tag.id: tag.text},
                  ))
              .toList()));
      RepositoryProvider.of<AccountsRepository>(ctx).update(account.copyWith(
          importedDecks: <int>[
            ...account.importedDecks,
            collectionState.collection.id
          ]));
    }
  }

  void _share(BuildContext ctx, CollectionDetailLoadSuccess collectionState) {
    final subject = '${L10n.of(ctx)!.t8('Collection.title')}: '
        '${collectionState.collection.name}';
    Share.share(
        '$subject\n$WEB_URL/#/collections/${collectionState.collection.id}',
        subject: subject);
  }
}
