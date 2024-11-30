import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/widgets/collection/collection.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:repository/repository.dart';
import 'package:share_plus/share_plus.dart';

import '../models/models.dart';
import '../paths/paths.dart';
import '../theme.dart';

typedef OnImportCallback = Function(List<VerseEntity> verses);

class CollectionDetailScreen extends StatelessWidget {
  const CollectionDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CollectionDetailBloc, CollectionDetailState>(
        builder: (BuildContext ctx, CollectionDetailState state) {
      final auth = BlocProvider.of<AuthBloc>(ctx).state;
      if (state is CollectionDetailLoadSuccess) {
        final hasCurrentAccount = I<CurrentAccount>().id > -1;
        return Scaffold(
            appBar: AppBar(
              title: Text(state.collection.name),
              actions: [
                IconButton(
                    disabledColor: AppTheme.dark.disabledColor,
                    tooltip: L10n.of(ctx).t8('Verses.import') +
                        (auth is AccessRemote  // todo: AccessLocal
                            ? hasCurrentAccount
                                ? ''
                                : ' (${L10n.of(ctx).t8('Account.missing')})'
                            : ' (${L10n.of(ctx).t8('User.login.required')})'),
                    icon: const Icon(Icons.download_rounded),
                    onPressed: auth is AccessRemote &&  // todo: AccessLocal
                            hasCurrentAccount &&
                            state.collection.verses.isNotEmpty &&
                            I<CurrentAccount>().id != state.collection.publisher.id
                        ? () => _import(ctx, state)
                        : null),
                IconButton(
                    tooltip: L10n.of(ctx).t8('Collection.share'),
                    icon: const Icon(Icons.share_rounded),
                    onPressed: () => _share(ctx, state)),
              ],
            ),
            body: Stack(children: [
              SingleChildScrollView(
                  child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                      child: Container(
                    color: Theme.of(ctx).colorScheme.surfaceContainerLowest,
                    child: Material(
                      type: MaterialType.transparency,
                      child: CollectionContent(
                        state.collection,
                        hasFixedHeight: false,
                      ),
                    ),
                  )),
                  const Divider(thickness: 1.0, height: 0),
                  Flexible(
                    child: ValueListenableBuilder<Box>(
                        valueListenable: I<Settings>()
                            .listenable(keys: Settings.VERSES_LIST_TIPS),
                        builder: (context, bx, wdg) {
                          return VersesList(
                            verses: state.collection.verses,
                            createTile: (verse) => SimpleVerseTile(
                              verse,
                              onTap: () => _goToFlashcard(
                                  ctx, state.collection.id, verse),
                            ),
                            tips: _tips(ctx, state.collection.verses),
                          );
                        }),
                  )
                ],
              )),
              if (state.isUpdating) const LoadingIndicator(),
            ]));
      } else {
        return Scaffold(
          appBar: AppBar(),
          body: const LoadingIndicator(),
        );
      }
    });
  }

  _goToFlashcard(BuildContext ctx, int collectionId, Verse verse) {
    BlocProvider.of<NavigationCubit>(ctx).go(
        CollectionFlashcardPath(id: collectionId, verseId: verse.id),
        propagates: true);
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
        '$subject\n$WEB_URL/collections/${collectionState.collection.id}',
        subject: subject);
  }

  List<Tip> _tips(BuildContext ctx, List<Verse> verses) {
    final s = I<Settings>();
    final tipIconColor =  Theme.of(ctx).disabledColor;
    return [
      if ((s.getBool(Settings.TIP_COLLECTION_VERSE) ?? true) &&
          verses.isNotEmpty)
        Tip(
            settingKey: Settings.TIP_COLLECTION_VERSE,
            icon: Icon(Icons.school_rounded, color: tipIconColor),
            l10nKey: 'Tip.collection.verse'),
    ];
  }
}
