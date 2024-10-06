import 'package:app_core/app_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';
import 'package:share_plus/share_plus.dart';

import '../blocs/blocs.dart';
import '../models/models.dart';
import '../paths/paths.dart';
import '../routers/routers.dart';
import '../screens/screens.dart';
import 'navigators.dart';

class HomeNavigator extends InnerNavigator {
  static final _log = Logger('HomeNavigator');
  late final FlashcardBloc _flashcardBloc = I<HomeFlashcardBloc>();

  HomeNavigator(super.navigatorKey, {super.key, required super.onNotify});

  @override
  Widget build(BuildContext context) {
    final path = nav.state;
    return Navigator(
      key: navigatorKey,
      pages: [
        FadeAnimationPage(
          child: _home(),
          key: const ValueKey('HomePage'),
        ),
        if (path is HomeFlashcardPath) ...[
          MaterialPage(
            child: _flashcardScreen(context),
            key: const ValueKey('FlashcardPage'),
          ),
          if (path is HomeStudyPath)
            MaterialPage(
              child: _studyScreen(),
              key: const ValueKey('StudyPage'),
            ),
          if (path is HomeEditPath)
            CupertinoPage(
              child: _verseEditScreen(),
              key: const ValueKey('VerseEditPage'),
            ),
        ],
        if (path is HomeCreatePath)
          CupertinoPage(
            child: _verseAddScreen(context, path.data),
            key: const ValueKey('VerseAddPage'),
          )
      ],
      onPopPage: (route, result) {
        if (path is ChildPath) nav.go((path as ChildPath).parent);
        return popPage(route, result);
      },
    );
  }

  Widget _flashcardScreen(BuildContext ctx) {
    return BlocProvider<FlashcardBloc>.value(
      value: _flashcardBloc,
      child: FlashcardScreen(
        onEdit: (verse) =>
            nav.updateHomeFlashcard(id: verse.id, activity: HomeActivity.edit),
        onStudy: (verse) =>
            nav.updateHomeFlashcard(id: verse.id, activity: HomeActivity.study),
        onShare: (verse) => Share.share(
            '${verse.passage}\n\n${VerseService().subject(verse)}\n$WEB_URL',
            subject: VerseService().subject(verse)),
      ),
    );
  }

  Widget _home() => Builder(builder: (ctx) {
        return MultiBlocProvider(
            providers: [
              BlocProvider<TabBloc>.value(value: I<TabBloc>()),
              BlocProvider<FilteredVersesBloc>.value(
                  value: I<FilteredVersesBloc>()),
              BlocProvider<FlashcardBloc>.value(value: _flashcardBloc),
              BlocProvider<SelectionBloc>(
                  create: (ctx) => SelectionBloc(
                      tabBloc: I<TabBloc>(), versesBloc: I<VersesBloc>())),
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
      return BlocProvider<StudyBloc>(
          create: (ctx) => StudyBloc(flashcardBloc: _flashcardBloc),
          child: const StudyScreen());
    });
  }

  Widget _verseAddScreen(BuildContext ctx, String? data) => EditVerseScreen(
        onSave: (context, created) async {
          final accountsBloc = BlocProvider.of<AccountsBloc>(ctx);
          var account = I<CurrentAccount>().state!;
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
          I<UndoBloc>().add(UndoAdded([
            Undo(EntityAction.create, <VerseEntity>[Verse.fromEntity(created)]),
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
            I<UndoBloc>().add(UndoAdded([
              Undo(EntityAction.update, <VerseEntity>[origin]),
            ]));
            _flashcardBloc.add(FlashcardVerseUpdated(verse));
          },
          verse: (_flashcardBloc.state as FlashcardRun).verse);
    });
  }
}
