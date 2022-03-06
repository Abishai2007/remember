import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';
import 'package:share_plus/share_plus.dart';

import '../blocs/blocs.dart';
import '../models/models.dart';
import '../routers/routers.dart';
import '../screens/screens.dart';
import '../utils/const.dart';
import 'navigators.dart';

class HomeNavigator extends BaseNavigator<HomePath> {
  const HomeNavigator(HomePath path, {required void Function() onNotify})
      : super(path, onNotify: onNotify);

  @override
  Widget build(BuildContext ctx) {
    final nav = BlocProvider.of<NavigationCubit>(ctx);
    return MultiBlocProvider(
      providers: [
        BlocProvider<FlashcardBloc>(
            create: (BuildContext context) => HomeFlashcardBloc(
                FlashcardLoadInProgress(),
                versesBloc: BlocProvider.of<VersesBloc>(context),
                scoresBloc: BlocProvider.of<ScoresBloc>(context),
                versesRepository:
                    RepositoryProvider.of<VersesRepository>(context),
                nav: nav)),
        BlocProvider<TaggedVersesBloc>(
            create: (ctx) => TaggedVersesBloc(
                versesBloc: BlocProvider.of<VersesBloc>(ctx),
                tagsBloc: BlocProvider.of<TagsBloc>(ctx))),
      ],
      child: Navigator(
        key: BaseNavigator.navigatorKey,
        pages: [
          FadeAnimationPage(
            child: _home(),
            key: ValueKey('HomePage'),
          ),
          if (path.id != null) ...[
            MaterialPage(
              child: _flashcardScreen(ctx),
              key: ValueKey('FlashcardPage'),
            ),
            if (path.activity == 'study')
              CupertinoPage(
                child: _studyScreen(),
                key: ValueKey('StudyPage'),
              ),
            if (path.activity == 'edit')
              CupertinoPage(
                child: _verseEditScreen(),
                key: ValueKey('VerseEditPage'),
              ),
          ],
          if (path.activity == 'add')
            CupertinoPage(
              child: _verseAddScreen(ctx),
              key: ValueKey('VerseAddPage'),
            )
        ],
        onPopPage: (route, result) {
          if (path.activity != null) {
            nav.go(HomePath(id: path.id));
          } else if (path.id != null) {
            nav.go(HomePath());
          }
          return popPage(route, result);
        },
      ),
    );
  }

  Widget _flashcardScreen(BuildContext ctx) {
    final nav = BlocProvider.of<NavigationCubit>(ctx);
    return FlashcardScreen(
      onEdit: (verse) => nav.go(HomePath(id: verse.id, activity: 'edit')),
      onStudy: (verse) => nav.go(HomePath(id: verse.id, activity: 'study')),
      onShare: (verse) => Share.share(
          '${verse.passage}\n\n${VerseService().subject(verse)}\n$WEB_URL',
          subject: VerseService().subject(verse)),
    );
  }

  Widget _home() => Builder(builder: (ctx) {
        final taggedVersesBloc = BlocProvider.of<TaggedVersesBloc>(ctx);
        return MultiBlocProvider(
            providers: [
              BlocProvider<TabBloc>(create: (context) => TabBloc()),
              BlocProvider<FilteredVersesBloc>(
                  create: (ctx) => FilteredVersesBloc(
                      versesBloc: BlocProvider.of<TaggedVersesBloc>(ctx))),
            ],
            child: MultiBlocProvider(
                providers: [
                  BlocProvider<SelectionBloc>(
                      create: (ctx) => SelectionBloc(
                          tabBloc: BlocProvider.of<TabBloc>(ctx),
                          versesBloc: BlocProvider.of<VersesBloc>(ctx))),
                  BlocProvider<OrderedVersesAllBloc>(
                      // todo: inject them only before they're needed
                      create: (ctx) => OrderedVersesAllBloc(
                          filteredBloc:
                              BlocProvider.of<FilteredVersesBloc>(ctx))),
                  BlocProvider<OrderedVersesNewBloc>(
                      create: (ctx) => OrderedVersesNewBloc(
                          filteredBloc:
                              BlocProvider.of<FilteredVersesBloc>(ctx))),
                  BlocProvider<OrderedVersesDueBloc>(
                      create: (ctx) => OrderedVersesDueBloc(
                          filteredBloc:
                              BlocProvider.of<FilteredVersesBloc>(ctx))),
                  BlocProvider<OrderedVersesKnownBloc>(
                      create: (ctx) => OrderedVersesKnownBloc(
                          filteredBloc:
                              BlocProvider.of<FilteredVersesBloc>(ctx))),
                ],
                child: BlocBuilder<TaggedVersesBloc, TaggedVersesState>(
                    bloc: taggedVersesBloc,
                    buildWhen: (prev, next) =>
                        next is TaggedVersesLoadSuccess &&
                        (prev is! TaggedVersesLoadSuccess ||
                            prev.isBoxedView != next.isBoxedView),
                    builder: (context, state) {
                      bool isBoxedView = state is! TaggedVersesLoadSuccess ||
                          state.isBoxedView;
                      return HomeScreen(isBoxedView,
                          key: ValueKey(isBoxedView));
                    })));
      });

  Builder _studyScreen() {
    return Builder(builder: (context) {
      final verse =
          (BlocProvider.of<FlashcardBloc>(context).state as FlashcardRun).verse;
      return BlocProvider<StudyBloc>(
          create: (ctx) => StudyBloc()..add(StudyStarted(verse)),
          child: StudyScreen());
    });
  }

  Widget _verseAddScreen(BuildContext ctx) =>
      EditVerseScreen(onSave: (context, verse) async {
        final accountsBloc = BlocProvider.of<AccountsBloc>(ctx);
        var account = (accountsBloc.state as AccountsLoadSuccess).current!;
        if (verse.source != account.defaultSource) {
          if (verse.source == null) {
            account = account.copyWith(nullValues: ['defaultSource']);
          } else {
            account = account.copyWith(defaultSource: verse.source);
          }
          await RepositoryProvider.of<AccountsRepository>(ctx).update(account);
          accountsBloc.add(EntitiesUpdated<Account>([account], persist: false));
        }
        await RepositoryProvider.of<VersesRepository>(ctx).create(verse);
        BlocProvider.of<VersesBloc>(ctx)
            .add(EntitiesAdded<Verse>([verse], persist: false));
      });

  Widget _verseEditScreen() {
    return Builder(builder: (ctx) {
      return EditVerseScreen(
          onSave: (context, verse) async {
            await RepositoryProvider.of<VersesRepository>(ctx).update(verse);
            BlocProvider.of<VersesBloc>(ctx)
                .add(EntitiesUpdated<Verse>([verse], persist: false));
            BlocProvider.of<FlashcardBloc>(context)
                .add(FlashcardVerseUpdated(verse));
          },
          verse: (BlocProvider.of<FlashcardBloc>(ctx).state as FlashcardRun)
              .verse);
    });
  }
}
