import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:message_core/message_core.dart';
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
import 'package:repository/repository.dart';

import '../utils/build_context.dart';
import 'fade_animation_page.dart';

class AppRouterDelegate extends RouterDelegate<AppRoutePath>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<AppRoutePath> {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  final NavigationCubit _nav;
  final FlashcardBloc _flashcardBloc;
  final StudyBloc _studyBloc;

  AppRouterDelegate(
      {required NavigationCubit nav,
      required VersesBloc versesBloc,
      required ScoresBloc scoresBloc,
      required VersesRepository versesRepository})
      : _nav = nav,
        _flashcardBloc = FlashcardBloc(FlashcardLoadInProgress(),
            versesBloc: versesBloc,
            scoresBloc: scoresBloc,
            versesRepository: versesRepository,
            nav: nav),
        _studyBloc = StudyBloc();

  @override
  Widget build(BuildContext ctx) {
    final path = _nav.state;
    return MultiBlocProvider(
        providers: [
          // todo: list must not be empty
          _taggedVersesBloc(ctx),
          if (path is HomePath) BlocProvider.value(value: _flashcardBloc),
          if (path is HomePath) BlocProvider.value(value: _studyBloc),
        ],
        child: Navigator(
          key: navigatorKey,
          pages: [
            if (path is AccountCreatePath)
              FadeAnimationPage(
                child: _accountCreate(ctx),
                key: ValueKey('AccountCreatePage'),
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
            if (path is HomePath) ...[
              FadeAnimationPage(
                child: _home(ctx),
                key: ValueKey('HomePage'),
              ),
              if (path.id != null) ...[
                MaterialPage(
                  child: _flashcards(ctx),
                  key: ValueKey('FlashcardPage'),
                ),
                if (path.activity == 'study')
                  CupertinoPage(
                    child: _study(ctx),
                    key: ValueKey('StudyPage'),
                  ),
                if (path.activity == 'edit')
                  CupertinoPage(
                    child: _verseEdit(ctx),
                    key: ValueKey('VerseEditPage'),
                  ),
              ],
              if (path.activity == 'add')
                CupertinoPage(
                  child: _verseAdd(ctx),
                  key: ValueKey('VerseAddPage'),
                )
            ],
            if (path is CollectionsPath) ...[
              FadeAnimationPage(
                child: _collections(ctx),
                key: ValueKey('CollectionsPage'),
              ),
              if (path.activity == 'imported')
                CupertinoPage(
                    child: _imported(ctx), key: ValueKey('ImportedPage'))
              else if (path.activity == 'publish')
                CupertinoPage(child: _decks(ctx), key: ValueKey('DecksPage'))
              else if (path.id != null)
                CupertinoPage(
                    child: _collectionDetail(ctx, path.id!),
                    key: ValueKey('CollectionDetailPage-${path.id}'))
            ],
            if (path is ScoresPath)
              FadeAnimationPage(
                child: ScoresScreen(),
                key: ValueKey('ScoresPage'),
              ),
            if (path is TagsPath) ...[
              FadeAnimationPage(
                child: TagsScreen(),
                key: ValueKey('TagsPage'),
              ),
              if (path.activity == 'bin')
                FadeAnimationPage(
                  child: _tagBin(ctx),
                  key: ValueKey('TagsBinPage'),
                ),
            ],
            if (path is VerseBinPath)
              FadeAnimationPage(
                child: _verseBin(ctx, currentAccount(ctx)!),
                key: ValueKey('VerseBinPage'),
              ),
          ],
          onPopPage: (route, result) {
            if (path is CollectionsPath &&
                (path.id != null || path.activity != null)) {
              _nav.go(CollectionsPath());
            } else if (path is HomePath) {
              if (path.activity != null) {
                _nav.go(HomePath(id: path.id));
              } else if (path.id != null) {
                _nav.go(HomePath());
              }
            } else if (path is TagsPath && path.activity != null) {
              _nav.go(TagsPath());
            }
            /*else if (!(path is HomePath)) {
              _nav.go(HomePath());   // not working with Android back button
            }*/
            notifyListeners();
            return route.didPop(result);
          },
        ));
  }

  @override
  Future<bool> popRoute() {
    // todo: close dialog before navigating (useRootNavigator: false)
    // todo: keep track of open dialogs in AppRoutePath
    if ((_nav.state is AccountEditPath)) {
      _nav.go(HomePath());
      return SynchronousFuture<bool>(true);
    } else {
      return super.popRoute();
    }
  }

  @override
  Future<void> setNewRoutePath(AppRoutePath path) async {
    // This is not required for inner router delegate because it does not
    // parse route
    assert(false);
  }

  /* BLOCS */

  BlocProvider<TaggedVersesBloc> _taggedVersesBloc(BuildContext ctx) =>
      BlocProvider<TaggedVersesBloc>(
          create: (ctx) => TaggedVersesBloc(
              versesBloc: BlocProvider.of<VersesBloc>(ctx),
              tagsBloc: BlocProvider.of<TagsBloc>(ctx)));

  /* PAGES */

  Widget _accountCreate(BuildContext ctx) =>
      EditAccountScreen(onSave: (context, account) async {
        await RepositoryProvider.of<AccountsRepository>(ctx).create(account);
        Settings().putInt(Settings.CURRENT_ACCOUNT, account.id);
        BlocProvider.of<AccountsBloc>(ctx)
            .add(EntitiesAdded<Account>([account], persist: false));
        _nav.go(HomePath());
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
          _nav.go(HomePath());
        },
        onDelete: (context, account) async {
          final deleted = account.copyWith(deleted: true);
          await repository.update(account.copyWith(deleted: true));
          bloc.add(EntitiesUpdated<Account>([deleted], persist: false));
          _nav.go(HomePath());
        },
        account: currentAccount);
  }

  Widget _collectionDetail(BuildContext ctx, int id) =>
      BlocProvider<CollectionDetailBloc>(
          create: (ctx) => CollectionDetailBloc(
                service: CollectionService(http.Client()),
                accountsRepository:
                    RepositoryProvider.of<AccountsRepository>(ctx),
                tagsRepository: RepositoryProvider.of<TagsRepository>(ctx),
                tagsBloc: BlocProvider.of<TagsBloc>(ctx),
                versesBloc: BlocProvider.of<VersesBloc>(ctx),
                nav: _nav,
              )..add(CollectionDetailLoaded(id)),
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
                  : L10n.current.locale
                      .languageCode))); // todo: improve for Chinese
      },
      child: CollectionsScreen());

  Widget _imported(BuildContext ctx) => BlocProvider<CollectionsBloc>(
      create: (ctx) {
        return ImportedBloc(CollectionService(http.Client()),
            accountsBloc: BlocProvider.of<AccountsBloc>(ctx))
          ..add(CollectionsInitiated(Query(
              language: currentAccount(ctx)?.language != null
                  ? currentAccount(ctx)?.language.substring(0, 2)
                  : null))); // todo: improve for Chinese
      },
      child: ImportedScreen());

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
          ], child: HomeScreen(_nav)));

  Widget _scores(BuildContext ctx) => MultiBlocProvider(providers: [
        BlocProvider<FilteredVersesBloc>(
            create: (ctx) => FilteredVersesBloc(
                  versesBloc: BlocProvider.of<TaggedVersesBloc>(ctx),
                ))
      ], child: ScoresScreen());

  Widget _study(BuildContext ctx) {
    return StudyScreen();
  }

  Widget _tags(BuildContext ctx) => TagsScreen();

  Widget _tagBin(BuildContext ctx) => BlocProvider<BinBloc<TagEntity>>(
      create: (ctx) => BinBloc<TagEntity>(
            initialState: BinLoadInProgress<TagEntity>(),
            repository: RepositoryProvider.of<TagsRepository>(ctx),
            entitiesBloc: BlocProvider.of<TagsBloc>(ctx),
          )..add(BinLoaded<TagEntity>(account: currentAccount(ctx))),
      child: BinScreen<TagEntity>(typeIcon: Icons.label_rounded));

  Widget _verseAdd(BuildContext ctx) =>
      EditVerseScreen(onSave: (context, verse) async {
        await RepositoryProvider.of<VersesRepository>(ctx).create(verse);
        BlocProvider.of<VersesBloc>(ctx)
            .add(EntitiesAdded<Verse>([verse], persist: false));
      });

  Widget _verseEdit(BuildContext ctx) => EditVerseScreen(
      onSave: (context, verse) async {
        await RepositoryProvider.of<VersesRepository>(ctx).update(verse);
        BlocProvider.of<VersesBloc>(ctx)
            .add(EntitiesUpdated<Verse>([verse], persist: false));
        _flashcardBloc.add(FlashcardVerseUpdated(verse));
      },
      verse: (_flashcardBloc.state as FlashcardRun).verse);

  Widget _verseBin(BuildContext ctx, Account account) =>
      BlocProvider<BinBloc<VerseEntity>>(
          create: (ctx) => BinBloc<VerseEntity>(
                initialState: BinLoadInProgress<VerseEntity>(),
                repository: RepositoryProvider.of<VersesRepository>(ctx),
                entitiesBloc: BlocProvider.of<VersesBloc>(ctx),
              )..add(BinLoaded<VerseEntity>(account: account)),
          child: BinScreen<VerseEntity>(typeIcon: Icons.menu_book_rounded));
}
