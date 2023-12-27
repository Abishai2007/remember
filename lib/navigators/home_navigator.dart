import 'package:app_core/app_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:share_plus/share_plus.dart';

import '../blocs/blocs.dart';
import '../models/models.dart';
import '../routers/routers.dart';
import '../screens/screens.dart';
import 'navigators.dart';

class HomeNavigator extends BaseNavigator<HomePath> {
  static final _log = Logger('HomeNavigator');
  late NavigationCubit _nav;
  late FlashcardBloc _flashcardBloc;

  HomeNavigator(super.path, {super.key, required super.onNotify});

  @override
  Widget build(BuildContext ctx) {
    _init(ctx);
    return Navigator(
      key: BaseNavigator.navigatorKey,
      pages: [
        FadeAnimationPage(
          child: _home(),
          key: const ValueKey('HomePage'),
        ),
        if (path.id != null) ...[
          MaterialPage(
            child: _flashcardScreen(ctx),
            key: const ValueKey('FlashcardPage'),
          ),
          if (path.activity == HomeActivity.study)
            MaterialPage(
              child: _studyScreen(),
              key: const ValueKey('StudyPage'),
            ),
          if (path.activity == HomeActivity.edit)
            CupertinoPage(
              child: _verseEditScreen(),
              key: const ValueKey('VerseEditPage'),
            ),
        ],
        if (path.activity == HomeActivity.add)
          CupertinoPage(
            child: _verseAddScreen(ctx, path.data),
            key: const ValueKey('VerseAddPage'),
          )
      ],
      onPopPage: (route, result) {
        if (path.activity != null) {
          _nav.go(HomePath(path.box, id: path.id));
        } else if (path.id != null) {
          _nav.go(HomePath(path.box));
        }
        return popPage(route, result);
      },
    );
  }

  Widget _flashcardScreen(BuildContext ctx) {
    // todo: wait for verses
    _updateFlashcardBloc();
    return BlocProvider<FlashcardBloc>.value(
      value: _flashcardBloc,
      child: FlashcardScreen(
        onEdit: (verse) =>
            _nav.updateHome(id: verse.id, activity: HomeActivity.edit),
        onStudy: (verse) =>
            _nav.updateHome(id: verse.id, activity: HomeActivity.study),
        onShare: (verse) => Share.share(
            '${verse.passage}\n\n${VerseService().subject(verse)}\n$WEB_URL',
            subject: VerseService().subject(verse)),
      ),
    );
  }

  Widget _home() => Builder(builder: (ctx) {
        return MultiBlocProvider(
            providers: [
              BlocProvider<TabBloc>.value(value: di<TabBloc>()),
              BlocProvider<FilteredVersesBloc>.value(
                  value: di<FilteredVersesBloc>()),
              BlocProvider<FlashcardBloc>.value(value: _flashcardBloc),
              BlocProvider<SelectionBloc>(
                  create: (ctx) => SelectionBloc(
                      tabBloc: di<TabBloc>(), versesBloc: di<VersesBloc>())),
            ],
            child: BlocBuilder<TabBloc, TabState>(
                buildWhen: (prev, next) =>
                    prev.isBoxed != next.isBoxed ||
                    prev.launches != next.launches,
                builder: (context, state) {
                  return HomeScreen(state.isBoxed,
                      key: ValueKey('${state.isBoxed}${state.launches}'));
                }));
      });

  Builder _studyScreen() {
    return Builder(builder: (context) {
      final verse = (_flashcardBloc.state as FlashcardRun).verse;
      return BlocProvider<StudyBloc>(
          create: (ctx) => StudyBloc()..add(StudyStarted(verse)),
          child: StudyScreen());
    });
  }

  Widget _verseAddScreen(BuildContext ctx, String? data) => EditVerseScreen(
        onSave: (context, created) async {
          final accountsBloc = BlocProvider.of<AccountsBloc>(ctx);
          var account = di<CurrentAccount>().state!;
          if (created.source != account.defaultSource) {
            if (created.source == null) {
              account = account.copyWith(nullValues: ['defaultSource']);
            } else {
              account = account.copyWith(defaultSource: created.source);
            }
            await RepositoryProvider.of<AccountsRepository>(ctx)
                .update(account);
            accountsBloc
                .add(EntitiesUpdated<Account>([account], persist: false));
          }
          await RepositoryProvider.of<VersesRepository>(ctx).create(created);
          BlocProvider.of<VersesBloc>(ctx)
              .add(EntitiesAdded<VerseEntity>([created], persist: false));
          di<UndoBloc>().add(UndoAdded([
            Undo(EntityAction.create, <VerseEntity>[created]),
          ]));
        },
        sharedData: data,
      );

  Widget _verseEditScreen() {
    return Builder(builder: (ctx) {
      Verse origin = (_flashcardBloc.state as FlashcardRun).verse;
      return EditVerseScreen(
          onSave: (context, updated) async {
            await RepositoryProvider.of<VersesRepository>(ctx).update(updated);
            final verse = (await VerseService().fromEntities([updated]))[0];
            BlocProvider.of<VersesBloc>(ctx)
                .add(EntitiesUpdated<Verse>([verse], persist: false));
            di<UndoBloc>().add(UndoAdded([
              Undo(EntityAction.update, <VerseEntity>[origin]),
            ]));
            _flashcardBloc.add(FlashcardVerseUpdated(verse));
          },
          verse: (_flashcardBloc.state as FlashcardRun).verse);
    });
  }

  void _init(BuildContext ctx) {
    _nav = di<NavigationCubit>();
    _flashcardBloc = di<HomeFlashcardBloc>();
  }

  Future<(VerseBox?, List<Verse>)> _findBoxOfVerse() async {
    VerseBox? box;
    List<Verse> verses = [];

    if (di<TabBloc>().state.isBoxed) {
      final verseLists = await Future.wait([
        _orderedVerses(di<OrderedVersesNewBloc>()),
        _orderedVerses(di<OrderedVersesDueBloc>()),
        _orderedVerses(di<OrderedVersesKnownBloc>()),
      ]);
      final i = verseLists
          .indexWhere((verses) => verses.any((verse) => verse.id == path.id));
      if (i > -1) {
        box = VerseBox.values[i];
        verses = verseLists[i];
      }
    } else {
      final verses = await _orderedVerses(di<OrderedVersesAllBloc>());
      if (verses.any((verse) => verse.id == path.id)) {
        box = VerseBox.ALL;
      }
    }
    return (box, [...verses]);
  }

  Future<List<Verse>> _orderedVerses(OrderedVersesBloc bloc) {
    return bloc.stream
        .startWith(bloc.state)
        .where((orderedState) =>
            [OrderSuccess, OrderFailure].contains(orderedState.runtimeType))
        .map((orderedState) =>
            orderedState is OrderSuccess ? orderedState.verses : <Verse>[])
        .first;
  }

  Future<void> _updateFlashcardBloc() async {
    _log.fine(
        'HomeNavigator._updateFlashcardBloc(): path.reviewMode=${path.reviewMode}');
    var (box, verses) = await _findBoxOfVerse();
    if (path.reviewMode == null || box == null) {
      _nav.goHome();
      return; // RETURN
    }
    var index = 0;
    if (path.id != null) {
      index = verses.indexWhere((verse) => verse.id == path.id);
      if (index < 0) index = 0;
    }
    if (path.reviewMode != ReviewMode.review) {
      final first = verses.removeAt(index);
      if (path.reviewMode == ReviewMode.random) verses.shuffle();
      final inverseLimit = di<CurrentAccount>().inverseLimit;
      if (inverseLimit > 0 && verses.length > inverseLimit - 1) {
        verses = verses.sublist(0, inverseLimit - 1);
      }
      verses = [first, ...verses];
      index = 0;
    }
    _flashcardBloc.add(FlashcardLoaded(
        verses: verses,
        box: box,
        index: index,
        inverse: path.reviewMode != ReviewMode.review));
    _nav.updateHome(box: box);
  }
}
