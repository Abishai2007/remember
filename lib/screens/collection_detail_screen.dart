import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/utils/const.dart';
import 'package:remem_me/widgets/collection/collection.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:repository/repository.dart';
import 'package:share_plus/share_plus.dart';

import '../theme.dart';

typedef OnImportCallback = Function(List<VerseEntity> verses);

class CollectionDetailScreen extends StatelessWidget {
  final OnImportCallback onImport;

  const CollectionDetailScreen({Key? key, required this.onImport})
      : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<CollectionDetailBloc, CollectionDetailState>(
        builder: (BuildContext ctx, CollectionDetailState state) {
      final auth = BlocProvider.of<AuthBloc>(ctx).state;
      return state is CollectionDetailLoadSuccess
          ? Scaffold(
              appBar: AppBar(
                title: Text(state.collection.name),
                actions: [
                  IconButton(
                    disabledColor: AppTheme.appBar.disabledColor,
                      tooltip: L10n.of(ctx).t8('Verses.import') +
                          (auth is Authenticated
                              ? ''
                              : ' (' + L10n.of(ctx).t8('User.login.required') + ')'),
                      icon: Icon(Icons.download_rounded),
                      onPressed: auth is Authenticated
                          ? () => _import(ctx, state)
                          : null),
                  IconButton(
                      tooltip: L10n.of(ctx).t8('Collection.share'),
                      icon: Icon(Icons.share_rounded),
                      onPressed: () => _share(ctx, state)),
                ],
              ),
              body: Stack(children: [
                LayoutBuilder(
                    builder: (BuildContext ctx, BoxConstraints constraints) {
                  return Column(children: [
                    Container(
                        constraints: BoxConstraints(
                            maxHeight: constraints.maxHeight / 2),
                        child:
                            Card(child: CollectionContent(state.collection))),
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
    BlocProvider.of<CollectionDetailBloc>(ctx)
        .add(CollectionImported(collectionState.collection.id));
  }

  void _share(BuildContext ctx, CollectionDetailLoadSuccess collectionState) {
    final subject = '${L10n.of(ctx).t8('Collection.title')}: '
        '${collectionState.collection.name}';
    Share.share(
        '$subject\n$WEB_URL/#/collections/${collectionState.collection.id}',
        subject: subject);
  }
}
