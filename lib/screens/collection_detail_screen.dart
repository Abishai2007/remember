import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/collection_verses_bloc/collection_verses.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/widgets/collection/collection.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:repository_core/repository_core.dart';

import '../routes.dart';

typedef OnImportCallback = Function(List<VerseEntity> verses);

class CollectionDetailScreen extends StatelessWidget {
  final Collection collection;
  final OnImportCallback onImport;

  const CollectionDetailScreen(this.collection,
      {Key key, @required this.onImport})
      : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<CollectionVersesBloc, CollectionVersesState>(
        builder: (BuildContext ctx, CollectionVersesState state) {
      return Scaffold(
          appBar: AppBar(
            title: Text(collection.name),
            actions: [
              IconButton(
                  icon: Icon(Icons.download_sharp),
                  onPressed: () {
                    _import(ctx, state);
                  })
            ],
          ),
          body: Stack(children: [
            LayoutBuilder(builder:
                (BuildContext context, BoxConstraints viewportConstraints) {
              return SingleChildScrollView(
                  child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: viewportConstraints.maxHeight,
                      ),
                      child: Container(
                          color: Theme.of(ctx).dialogBackgroundColor,
                          child: CollectionContent(collection))));
            }),
            DraggableScrollableSheet(builder:
                (BuildContext context, ScrollController scrollController) {
              return state.status == FetchStatus.SUCCESS
                  ? VersesList(
                      controller: scrollController,
                      verses: state.verses,
                      createTile: (verse) => DefaultVerseTile(verse))
                  : Text('nothing');
            })
          ]));
    });
  }

  void _import(BuildContext ctx, CollectionVersesState collectionState) {
    final accountsState = BlocProvider.of<AccountsBloc>(ctx).state;
    if (accountsState is AccountsLoadSuccess &&
        accountsState.currentAccount != null) {
      final tag =
          TagEntity(collection.label, account: accountsState.currentAccount.id);
      BlocProvider.of<ProgressBloc>(ctx).stream
          .where(
              (state) => state.id == tag.id && state.progress == Progress.STOP)
          .listen((state) {
        BlocProvider.of<VersesBloc>(ctx)
            .add(EntitiesAdded(collectionState.verses
                .map((verse) => verse.copyWith(
                      account: accountsState.currentAccount.id,
                      tags: {tag.id: tag.text},
                    ))
                .toList()));
        Navigator.of(ctx).popUntil(ModalRoute.withName(RememMeRoutes.home));
      });
      BlocProvider.of<ProgressBloc>(ctx).add(ProgressStarted(tag.id));
      BlocProvider.of<TagsBloc>(ctx).add(EntitiesAdded<TagEntity>([tag]));
    }
  }
}
