import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/accounts/accounts.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/navigation/navigation.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/routers/routers.dart';
import 'package:remem_me/screens/collection_detail_screen.dart';
import 'package:remem_me/screens/flashcard_screen.dart';
import 'package:remem_me/screens/scores_screen.dart';
import 'package:remem_me/screens/screens.dart';
import 'package:remem_me/screens/tags_screen.dart';
import 'package:remem_me/services/collection_service.dart';
import 'package:remem_me/utils/build_context.dart';
import 'package:repository_core/repository_core.dart';
import 'package:repository_hive/repository_hive.dart';
import 'package:http/http.dart' as http;
import 'package:repository_http/repository_http.dart';
import '../utils/build_context.dart';

import 'fade_animation_page.dart';

class AppRouterDelegate extends RouterDelegate<AppRoutePath>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<AppRoutePath> {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  final NavigationCubit nav;

  AppRouterDelegate(this.nav);

  @override
  Widget build(BuildContext ctx) {
    final path = nav.state;
    return MultiBlocProvider(
        providers: [
          // todo: list must not be empty
          _taggedVersesBloc(ctx),
          if (path is HomePath) _flashcardBloc(ctx),
        ],
        child: Navigator(
          key: navigatorKey,
          pages: [
            if (path is AccountAddPath)
              FadeAnimationPage(
                child: _accountAdd(ctx),
                key: ValueKey('AccountAddPage'),
              ),
            if (path is AccountBinPath)
              FadeAnimationPage(
                child: _accountBin(ctx),
                key: ValueKey('AccountBinPage'),
              ),
            if (path is AccountEditPath)
              FadeAnimationPage(
                child: _accountEdit(ctx, currentAccount(ctx)!),
                key: ValueKey('AccountEditPage'),
              ),
            if (path is DecksPath)
              FadeAnimationPage(
                child: _decks(ctx),
                key: ValueKey('DecksPage'),
              ),
            if (path is HomePath) ...[
              FadeAnimationPage(
                child: _home(ctx),
                key: ValueKey('HomeScreen'),
              ),
              if (path.id != null)
                MaterialPage(
                    child: _flashcards(ctx), key: ValueKey('FlashcardScreen')),
              if (path.activity == 'add') ...[
                CupertinoPage(child: _verseAdd(ctx))
              ]
            ],
            if (path is CollectionsPath) ...[
              FadeAnimationPage(
                child: _collections(ctx),
                key: ValueKey('CollectionsScreen'),
              ),
              if (path.id != null)
                CupertinoPage(
                    child: _collectionDetail(ctx, path.id!),
                    key: ValueKey('CollectionDetailScreen-${path.id}'))
            ],
            if (path is ScoresPath)
              FadeAnimationPage(
                child: ScoresScreen(),
                key: ValueKey('ScoresScreen'),
              ),
            if (path is TagsPath) ...[
              FadeAnimationPage(
                child: TagsScreen(),
                key: ValueKey('TagsScreen'),
              ),
              if (path.activity == 'bin')
                FadeAnimationPage(
                  child: _tagBin(ctx, currentAccount(ctx)!),
                  key: ValueKey('TagsScreen'),
                ),
            ],
            if (path is VerseBinPath)
              FadeAnimationPage(
                child: _verseBin(ctx, currentAccount(ctx)!),
                key: ValueKey('VerseBinPage'),
              ),
          ],
          onPopPage: (route, result) {
            if (path is CollectionsPath && path.id != null) {
              nav.go(CollectionsPath());
            } else if (path is HomePath) {
              if (path.activity != null) {
                nav.go(HomePath(id: path.id));
              } else if (path.id != null) {
                nav.go(HomePath());
              }
            }
            notifyListeners();
            return route.didPop(result);
          },
        ));
  }

  @override
  Future<void> setNewRoutePath(AppRoutePath path) async {
    // This is not required for inner router delegate because it does not
    // parse route
    assert(false);
  }

  /* BLOCS */

  BlocProvider<FlashcardBloc> _flashcardBloc(BuildContext ctx) =>
      BlocProvider<FlashcardBloc>(
          create: (ctx) => FlashcardBloc(FlashcardLoadInProgress(),
              versesBloc: BlocProvider.of<VersesBloc>(ctx),
              scoresBloc: BlocProvider.of<ScoresBloc>(ctx),
              versesRepository: RepositoryProvider.of<VersesRepository>(ctx),
              nav: nav));

  BlocProvider<TaggedVersesBloc> _taggedVersesBloc(BuildContext ctx) =>
      BlocProvider<TaggedVersesBloc>(
          create: (ctx) => TaggedVersesBloc(
              versesBloc: BlocProvider.of<VersesBloc>(ctx),
              tagsBloc: BlocProvider.of<TagsBloc>(ctx)));

  /* PAGES */

  Widget _accountAdd(BuildContext ctx) =>
      EditAccountScreen(onSave: (context, account) async {
        await RepositoryProvider.of<AccountsRepository>(ctx).create(account);
        Settings().saveInt(Settings.CURRENT_ACCOUNT, account.id);
        BlocProvider.of<AccountsBloc>(ctx)
            .add(EntitiesAdded<Account>([account], persist: false));
        // appBeamer.currentState!.routerDelegate.beamBack();
      });

  Widget _accountBin(BuildContext ctx) => BlocProvider<BinBloc<AccountEntity>>(
      create: (ctx) => BinBloc<AccountEntity>(
            initialState: BinLoadInProgress<AccountEntity>(),
            repository: RepositoryProvider.of<AccountsRepository>(ctx),
            entitiesBloc: BlocProvider.of<AccountsBloc>(ctx),
          )..add(BinLoaded<AccountEntity>()),
      child: BinScreen<AccountEntity>(typeIcon: Icons.folder_shared_rounded));

  Widget _accountEdit(BuildContext ctx, Account currentAccount) {
    final repository = RepositoryProvider.of<AccountsRepository>(ctx);
    final bloc = BlocProvider.of<AccountsBloc>(ctx);
    return EditAccountScreen(
        onSave: (context, account) async {
          await repository.update(account);
          BlocProvider.of<AccountsBloc>(ctx)
              .add(EntitiesUpdated<Account>([account], persist: false));
        },
        onDelete: (context, account) async {
          final deleted = account.copyWith(deleted: true);
          await repository.update(account.copyWith(deleted: true));
          bloc.add(EntitiesUpdated<Account>([deleted], persist: false));
        },
        account: currentAccount);
  }

  Widget _collectionDetail(BuildContext ctx, int id) =>
      BlocProvider<CollectionDetailBloc>(
          create: (ctx) =>
              CollectionDetailBloc(CollectionService(http.Client()))
                ..add(CollectionDetailLoaded(id)),
          child: CollectionDetailScreen(onImport: (verses) {
            BlocProvider.of<VersesBloc>(ctx)
                .add(EntitiesUpdated<Verse>(verses as List<Verse>));
          }));

  Widget _collections(BuildContext ctx) => BlocProvider<CollectionsBloc>(
      create: (ctx) {
        return CollectionsBloc(CollectionService(http.Client()))
          ..add(CollectionsInitiated(Query(
              language: currentAccount(ctx)?.language != null
                  ? currentAccount(ctx)?.language.substring(0, 2)
                  : null))); // todo: improve for Chinese
      },
      child: CollectionsScreen());

  Widget _decks(BuildContext ctx) => RepositoryProvider<DecksRepository>(
      create: (ctx) => DecksRepositoryHttp(
          ctx.read<AuthBloc>().service, ctx.read<HttpService>()),
      child: DecksScreen());

  Widget _flashcards(BuildContext ctx) => FlashcardScreen();

  Widget _home(BuildContext ctx) => MultiBlocProvider(
          providers: [
            BlocProvider<FilteredVersesBloc>(
                create: (ctx) => FilteredVersesBloc(
                    versesBloc: BlocProvider.of<TaggedVersesBloc>(ctx))),
            BlocProvider<TabBloc>(create: (context) => TabBloc()),
          ],
          child: MultiBlocProvider(providers: [
            BlocProvider<SelectionBloc>(
                create: (ctx) => SelectionBloc(
                    tabBloc: BlocProvider.of<TabBloc>(ctx),
                    versesBloc: BlocProvider.of<VersesBloc>(ctx))),
            BlocProvider<OrderedVersesAllBloc>(
                // todo: inject them only before they're needed
                create: (ctx) => OrderedVersesAllBloc(
                    filteredBloc: BlocProvider.of<FilteredVersesBloc>(ctx))),
            BlocProvider<OrderedVersesNewBloc>(
                create: (ctx) => OrderedVersesNewBloc(
                    filteredBloc: BlocProvider.of<FilteredVersesBloc>(ctx))),
            BlocProvider<OrderedVersesDueBloc>(
                create: (ctx) => OrderedVersesDueBloc(
                    filteredBloc: BlocProvider.of<FilteredVersesBloc>(ctx))),
            BlocProvider<OrderedVersesKnownBloc>(
                create: (ctx) => OrderedVersesKnownBloc(
                    filteredBloc: BlocProvider.of<FilteredVersesBloc>(ctx))),
          ], child: HomeScreen(nav)));

  Widget _scores(BuildContext ctx) => MultiBlocProvider(providers: [
        BlocProvider<FilteredVersesBloc>(
            create: (ctx) => FilteredVersesBloc(
                  versesBloc: BlocProvider.of<TaggedVersesBloc>(ctx),
                ))
      ], child: ScoresScreen());

  Widget _study(BuildContext ctx, Verse verse) => BlocProvider<StudyBloc>(
      create: (ctx) => StudyBloc()..add(StudyStarted(verse)),
      child: StudyScreen());

  Widget _tags(BuildContext ctx) => TagsScreen();

  Widget _tagBin(BuildContext ctx, Account account) =>
      BlocProvider<BinBloc<TagEntity>>(
          create: (ctx) => BinBloc<TagEntity>(
                initialState: BinLoadInProgress<TagEntity>(),
                repository: RepositoryProvider.of<TagsRepository>(ctx),
                entitiesBloc: BlocProvider.of<TagsBloc>(ctx),
              )..add(BinLoaded<TagEntity>(account: account)),
          child: BinScreen<TagEntity>(typeIcon: Icons.label_rounded));

  Widget _verseAdd(BuildContext ctx) =>
      EditVerseScreen(onSave: (context, verse) async {
        await RepositoryProvider.of<VersesRepository>(ctx).create(verse);
        BlocProvider.of<VersesBloc>(ctx)
            .add(EntitiesAdded<Verse>([verse], persist: false));
      });

  Widget _verseEdit(BuildContext ctx, Verse verse) => EditVerseScreen(
      onSave: (context, verse) async {
        await RepositoryProvider.of<VersesRepository>(ctx).update(verse);
        BlocProvider.of<VersesBloc>(ctx)
            .add(EntitiesUpdated<Verse>([verse], persist: false));
        // get FlashcardBloc from inner context (not provided in outer ctx)
        BlocProvider.of<FlashcardBloc>(context)
            .add(FlashcardVerseUpdated(verse));
      },
      verse: verse);

  Widget _verseBin(BuildContext ctx, Account account) =>
      BlocProvider<BinBloc<VerseEntity>>(
          create: (ctx) => BinBloc<VerseEntity>(
                initialState: BinLoadInProgress<VerseEntity>(),
                repository: RepositoryProvider.of<VersesRepository>(ctx),
                entitiesBloc: BlocProvider.of<VersesBloc>(ctx),
              )..add(BinLoaded<VerseEntity>(account: account)),
          child: BinScreen<VerseEntity>(typeIcon: Icons.menu_book_rounded));
}
