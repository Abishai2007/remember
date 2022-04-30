import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:app_core/app_core.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:share_plus/share_plus.dart';

import '../blocs/blocs.dart';
import '../models/collections/collections.dart';
import '../routers/routers.dart';
import '../screens/screens.dart';
import '../blocs/current_account/current_account.dart';
import '../services/collection_service.dart';
import '../services/verse_service.dart';
import '../utils/const.dart';
import 'navigators.dart';

class CollectionsNavigator extends BaseNavigator<CollectionsPath> {
  const CollectionsNavigator(CollectionsPath path,
      {required void Function() onNotify})
      : super(path, onNotify: onNotify);

  @override
  Widget build(BuildContext ctx) {
    final nav = BlocProvider.of<NavigationCubit>(ctx);
    return _collectionsProviders(
      child: Builder(builder: (ctx) {
        return Navigator(
            key: BaseNavigator.navigatorKey,
            pages: [
              FadeAnimationPage(
                child: _collectionsScreen(ctx),
                key: ValueKey('CollectionsPage'),
              ),
              if (path.activity == 'imported')
                CupertinoPage(
                    child: _importedScreen(ctx), key: ValueKey('ImportedPage'))
              else if (path.activity == 'publish')
                CupertinoPage(child: _decks(ctx), key: ValueKey('DecksPage'))
              else if (path.id != null)
                MaterialPage(
                    child: BlocProvider.value(
                        value: BlocProvider.of<CollectionDetailBloc>(ctx),
                        child: CollectionDetailScreen()),
                    key: ValueKey('CollectionDetailPage-${path.id}')),
              if (['flashcard', 'study'].contains(path.activity))
                MaterialPage(child: _flashcardScreen(path)),
              if (path.activity == 'study') CupertinoPage(child: _studyScreen())
            ],
            onPopPage: (route, result) {
              if (path.verseId != null && path.activity == 'study') {
                nav.go(CollectionsPath(
                    id: path.id, verseId: path.verseId, activity: 'flashcard'));
              } else if (path.verseId != null && path.activity == 'flashcard') {
                nav.go(CollectionsPath(id: path.id));
              } else if (path.id != null || path.activity != null) {
                nav.go(CollectionsPath());
              }
              return popPage(route, result);
            });
      }),
    );
  }

  Widget _collectionsProviders({required Widget child}) {
    return BlocProvider<CollectionDetailBloc>(
        create: (ctx) {
          final collectionBloc = CollectionDetailBloc(
            service: CollectionService(http.Client()),
            accountsRepository: RepositoryProvider.of<AccountsRepository>(ctx),
            tagsRepository: RepositoryProvider.of<TagsRepository>(ctx),
            tagsBloc: BlocProvider.of<TagsBloc>(ctx),
            versesBloc: BlocProvider.of<VersesBloc>(ctx),
            nav: BlocProvider.of<NavigationCubit>(ctx),
          );
          if (path.id != null) {
            collectionBloc.add(CollectionDetailLoaded(path.id!));
          }
          return collectionBloc;
        },
        child: BlocProvider<FlashcardBloc>(
            create: (ctx) => CollectionFlashcardBloc(
                collectionBloc: BlocProvider.of<CollectionDetailBloc>(ctx)),
            child: child));
  }

  Widget _collectionsScreen(BuildContext ctx) => BlocProvider<CollectionsBloc>(
      create: (ctx) {
        return CollectionsBloc(CollectionService(http.Client()))
          ..add(CollectionsInitiated(Query(
              language: inject.get<CurrentAccount>().state?.language != null
                  ? inject.get<CurrentAccount>().state?.language.substring(0, 2)
                  : L10n.current.locale
                      .languageCode))); // todo: improve for Chinese
      },
      child: CollectionsScreen());

  Widget _decks(BuildContext ctx) => RepositoryProvider<DecksRepository>(
      create: (ctx) => DecksRepositoryHttp(
          ctx.read<AuthBloc>().service, ctx.read<HttpService>()),
      child: DecksScreen());

  Widget _importedScreen(BuildContext ctx) => BlocProvider<CollectionsBloc>(
      create: (ctx) {
        return ImportedBloc(CollectionService(http.Client()))
          ..add(CollectionsInitiated(Query(
              language: inject.get<CurrentAccount>().state?.language != null
                  ? inject.get<CurrentAccount>().state?.language.substring(0, 2)
                  : null))); // todo: improve for Chinese
      },
      child: ImportedScreen());

  Widget _flashcardScreen(CollectionsPath path) {
    return Builder(builder: (ctx) {
      if (path.verseId != null)
        BlocProvider.of<FlashcardBloc>(ctx)
            .add(SingleFlashcardInitiated(path.verseId!));
      return FlashcardScreen(
        onStudy: (verse) => BlocProvider.of<NavigationCubit>(ctx).go(
            CollectionsPath(id: path.id, verseId: verse.id, activity: 'study')),
        onShare: (verse) => Share.share(
            '${verse.passage}\n\n${VerseService().subject(verse)}'
            '\n$WEB_URL/collections/${path.id}/${verse.id}',
            subject: VerseService().subject(verse)),
      );
    });
  }

  Widget _studyScreen() {
    return Builder(builder: (context) {
      final flashcardBloc = BlocProvider.of<FlashcardBloc>(context);
      return FutureBuilder<FlashcardState>(
          future: flashcardBloc.stream
              .startWith(flashcardBloc.state)
              .firstWhere((state) => state is SingleFlashcardRun),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              final state = snapshot.data!;
              if (state is SingleFlashcardRun) {
                return BlocProvider<StudyBloc>(
                    create: (ctx) =>
                        StudyBloc()..add(StudyStarted(state.verse)),
                    child: StudyScreen());
              }
            }
            return SizedBox.shrink();
          });
    });
  }
}
