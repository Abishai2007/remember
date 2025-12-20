import 'package:app_core/app_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/services/subscription_service.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:remem_me/widgets/loading_indicator.dart';
import 'package:repository/repository.dart';
import 'package:share_plus/share_plus.dart';

import '../blocs/blocs.dart';
import '../models/models.dart';
import '../paths/paths.dart';
import '../screens/screens.dart';
import '../services/text_service.dart';
import 'navigators.dart';

class HomeNavigator extends InnerNavigator {
  static final _log = Logger('HomeNavigator');
  late final FlashcardBloc _homeFlashcardBloc = I<HomeFlashcardBloc>();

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
            child: _flashcardScreen(context, path),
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

  Widget _flashcardScreen(BuildContext ctx, HomeFlashcardPath path) {
    return BlocProvider<FlashcardBloc>.value(
      value: _homeFlashcardBloc,
      child: BlocBuilder<AuthBloc, AuthState>(builder: (context, auth) {
        return FlashcardScreen(
          onEdit: (verse) => nav.go(path.edit),
          onStudy: (verse) => nav.go(path.study),
          onShare: (verse) => _share(context, verse, auth),
          onShareStop: (verse) => _shareStop(context, verse, auth),
        );
      }),
    );
  }

  Future<void> _share(BuildContext ctx, Verse verse, AuthState auth) async {
    try {
      verse = verse.copyWith(shared: DateService().today);
      await _updateShared(ctx, verse, auth);
    } on Exception catch (e) {
      _log.warning('Not shared: $e');
      SharePlus.instance.share(ShareParams(
        text: '${TextUtil.stripMarkup(verse.passage)}\n\n'
            '${VerseService().subject(verse)}'
            '\n$WEB_URL',
      ));
      return;
    }
    SharePlus.instance.share(ShareParams(
      text: '$WEB_URL/share/${verse.id}\n\n'
          '${TextUtil.stripMarkup(verse.passage)}\n\n'
          '${VerseService().subject(verse)}',
    ));
    return;
  }

  Future<void> _shareStop(BuildContext ctx, Verse verse, AuthState auth) async {
    try {
      verse = verse.copyWith(nullValues: ['shared']);
      await _updateShared(ctx, verse, auth);
    } on Exception catch (e) {
      _log.warning('Not stopped: $e');
    }
    return;
  }

  Future<void> _updateShared(
      BuildContext ctx, Verse verse, AuthState auth) async {
    if (auth is! AccessRemote) throw Exception('No remote access');
    final flashcardBloc = BlocProvider.of<FlashcardBloc>(ctx);
    final stampedVerse =
        await I<EntitiesRepositoryHttp<VerseEntity>>().update(verse);
    if (!kIsWeb) {
      await I<EntitiesRepositoryHive<VerseEntity>>().update(stampedVerse);
    }
    I<VersesBloc>().add(EntitiesUpdated([stampedVerse], persist: false));
    flashcardBloc.add(FlashcardVerseUpdated(verse));
  }

  Widget _home() => Builder(builder: (ctx) {
        return MultiBlocProvider(
            providers: [
              BlocProvider<TabBloc>.value(value: I<TabBloc>()),
              BlocProvider<FilteredVersesBloc>.value(
                  value: I<FilteredVersesBloc>()),
              BlocProvider<FlashcardBloc>.value(value: _homeFlashcardBloc),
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
          create: (ctx) => StudyBloc(flashcardBloc: _homeFlashcardBloc),
          child: const StudyScreen());
    });
  }

  Widget _verseAddScreen(BuildContext ctx, String? data) => BlocBuilder<
          CurrentAccount, Account?>(
      builder: (ctx, state) => state != null
          ? EditVerseScreen(
              key: ValueKey(data),
              account: state,
              onSave: (ctx, created) async {
                var account = state;
                final accountsBloc = BlocProvider.of<AccountsBloc>(ctx);
                final newDefaultSource = created.source ?? "";
                if (newDefaultSource != account.defaultSource) {
                  account = account.copyWith(defaultSource: newDefaultSource);
                  await RepositoryProvider.of<AccountsRepository>(ctx)
                      .update(account);
                  accountsBloc
                      .add(EntitiesUpdated<AccountEntity>([account], persist: false));
                }
                await RepositoryProvider.of<VersesRepository>(ctx)
                    .create(created);
                BlocProvider.of<VersesBloc>(ctx)
                    .add(EntitiesAdded<VerseEntity>([created], persist: false));
                I<UndoBloc>().add(UndoAdded([
                  Undo(EntityAction.create,
                      <VerseEntity>[Verse.fromEntity(created)]),
                ]));
              },
              sharedData: data,
            )
          : Scaffold(appBar: AppBar(), body: LoadingIndicator()));

  Widget _verseEditScreen() {
    return BlocBuilder<FlashcardBloc, FlashcardState>(
        bloc: _homeFlashcardBloc,
        buildWhen: (prev, next) =>
            prev is! FlashcardRun && next is FlashcardRun ||
            prev is FlashcardRun && next is! FlashcardRun,
        builder: (ctx, state) => state is FlashcardRun
            ? EditVerseScreen(
                account: I<CurrentAccount>().state!,
                onSave: (ctx, updated) async {
                  // Mark subscription verse as customized to prevent overwrite on sync
                  await I<SubscriptionService>().onUserEdit(updated);
                  await RepositoryProvider.of<VersesRepository>(ctx)
                      .update(updated);
                  final verse =
                      (await VerseService().fromEntities([updated]))[0];
                  BlocProvider.of<VersesBloc>(ctx)
                      .add(EntitiesUpdated<Verse>([verse], persist: false));
                  I<UndoBloc>().add(UndoAdded([
                    Undo(EntityAction.update, <VerseEntity>[state.verse]),
                  ]));
                  _homeFlashcardBloc.add(FlashcardVerseUpdated(verse));
                },
                verse: state.verse)
            : Scaffold(appBar: AppBar(), body: LoadingIndicator()));
  }
}
