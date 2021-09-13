import 'package:beamer/beamer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:remem_me/blocs/bin/bin.dart';
import 'package:remem_me/blocs/study/study.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/screens/bin_screen.dart';
import 'package:remem_me/screens/collection_detail_screen.dart';
import 'package:remem_me/screens/decks_screen.dart';
import 'package:remem_me/screens/flashcard_screen.dart';
import 'package:remem_me/screens/tags_screen.dart';
import 'package:repository_core/repository_core.dart';
import 'package:repository_hive/repository_hive.dart';
import 'package:repository_http/repository_http.dart';

import '../blocs/blocs.dart';
import '../models/collections/query.dart';
import '../screens/screens.dart';
import '../services/collection_service.dart';
import '../utils/build_context.dart';

final appBeamer = GlobalKey<BeamerState>();


class AppLocation extends BeamLocation<BeamState> {
  static const verseAdd = '/verse-add';
  static const verses = '/verses';
  static const verseEdit = '/verse-edit';
  static const verseBin = '/verse-bin';
  static const accountAdd = '/account-add';
  static const accountEdit = '/account-edit';
  static const accountBin = '/account-bin';
  static const scores = '/scores';
  static const tags = '/tags';
  static const tagBin = '/tag-bin';
  static const decks = '/decks';
  static const flashcards = '/flashcards';
  static const collections = '/collections';
  static const collection = '/collection';
  static const styles = '/styles';
  static const study = '/study';


  final VersesBloc versesBloc;
  final ScoresBloc scoresBloc;
  final VersesRepository versesRepository;
  final FlashcardBloc flashcardBloc;


  AppLocation(RouteInformation routeInformation,  {
    required this.versesBloc, required this.scoresBloc, required this.versesRepository,
}) : this.flashcardBloc =  FlashcardBloc(
    FlashcardLoadInProgress(),
    versesBloc: versesBloc,
    scoresBloc: scoresBloc,
    versesRepository: versesRepository,
    nav: NavigationCubit()
  ), super(routeInformation) {
    addListener(_listener);
  }


  void _listener() {
    if (!state.pathPatternSegments.contains(flashcards)) return;
    flashcardBloc.add(data as FlashcardEvent);
  }

  @override
  Widget builder(BuildContext context, Widget navigator) {
    return BlocProvider.value(
      value: flashcardBloc,
      child: navigator,
    );
  }


  @override
  List<String> get pathPatterns => [
    accountAdd,
    accountEdit,
    accountBin,
    verses,
    collections,
    decks,
    flashcards,
    verseAdd,
    verseEdit,
    verseBin,
    scores,
    study,
    tags,
    tagBin,
  ];

  @override
  List<BeamPage> buildPages(BuildContext ctx, BeamState state) {
    return [
      // Keep home page always in the page stack
      BeamPage(key: ValueKey(verses), title: 'Box', child: _box(ctx)),
      if (state.uri.pathSegments.contains(accountAdd.substring(1)))
        BeamPage(
            key: ValueKey(accountAdd),
            title: 'Add Account',
            child: _accountAdd(ctx)),
      if (state.uri.pathSegments.contains(accountEdit.substring(1)))
        BeamPage(
            key: ValueKey(accountEdit),
            title: 'Edit Account',
            child: _accountEdit(ctx, data as Account)),
      if (state.uri.pathSegments.contains(accountBin.substring(1)))
        BeamPage(
            key: ValueKey(accountBin),
            title: 'Account Bin',
            child: _accountBin(ctx)),
      if (state.uri.pathSegments.contains(collection.substring(1)))
        BeamPage(
            key: ValueKey(collection),
            title: 'Collection',
            child: _collection(ctx, state.pathPatternSegments[1] as int)),
      if (state.uri.pathSegments.contains(collections.substring(1)))
        BeamPage(
            key: ValueKey(collections),
            title: 'Collections',
            child: _collections(ctx)),
      if (state.uri.pathSegments.contains(decks.substring(1)))
        BeamPage(key: ValueKey(decks), title: 'Decks', child: _decks(ctx)),
      if (state.uri.pathSegments.contains(flashcards.substring(1)) ||
          state.uri.pathSegments.contains(verseEdit.substring(1)) ||
          state.uri.pathSegments.contains(study.substring(1)))
        BeamPage(
            key: ValueKey(flashcards),
            title: 'Flashcards',
            child: _flashcards(ctx)),
      if (state.uri.pathSegments.contains(scores.substring(1)))
        BeamPage(key: ValueKey(scores), title: 'Scores', child: _scores(ctx)),
      if (state.uri.pathSegments.contains(verseAdd.substring(1)))
        BeamPage(
            key: ValueKey(verseAdd), title: 'Add Verse', child: _verseAdd(ctx)),
      if (state.uri.pathSegments.contains(verseBin.substring(1)))
        BeamPage(
            key: ValueKey(verseBin),
            title: 'Verse Bin',
            child: _verseBin(ctx, data as Account)),
      if (state.uri.pathSegments.contains(verseEdit.substring(1)))
        BeamPage(
            key: ValueKey(verseEdit),
            title: 'Edit Verse',
            child: _verseEdit(ctx, data as Verse)),
      if (state.uri.pathSegments.contains(study.substring(1)))
        BeamPage(
            key: ValueKey(study),
            title: 'Study',
            child: _study(ctx, data as Verse)),
      if (state.uri.pathSegments.contains(tags.substring(1)))
        BeamPage(key: ValueKey(tags), title: 'Tags', child: _tags(ctx)),
      if (state.uri.pathSegments.contains(tagBin.substring(1)))
        BeamPage(
            key: ValueKey(tagBin),
            title: 'Tab Bin',
            child: _tagBin(ctx, data as Account)),
    ];
  }

  Widget _accountAdd(BuildContext ctx) =>
      EditAccountScreen(onSave: (context, account) async {
        await RepositoryProvider.of<AccountsRepository>(ctx).create(account);
        Settings().saveInt(Settings.CURRENT_ACCOUNT, account.id);
        BlocProvider.of<AccountsBloc>(ctx)
            .add(EntitiesAdded<Account>([account], persist: false));
        appBeamer.currentState!.routerDelegate.beamBack();
      });

  Widget _accountEdit(BuildContext ctx, Account currentAccount) {
    final repository = RepositoryProvider.of<AccountsRepository>(ctx);
    final bloc = BlocProvider.of<AccountsBloc>(ctx);
    return EditAccountScreen(
        onSave: (context, account) async {
          await repository.update(account);
          BlocProvider.of<AccountsBloc>(ctx)
              .add(EntitiesUpdated<Account>([account], persist: false));
          appBeamer.currentState!.routerDelegate.beamBack();
        },
        onDelete: (context, account) async {
          final deleted = account.copyWith(deleted: true);
          await repository.update(account.copyWith(deleted: true));
          bloc.add(EntitiesUpdated<Account>([deleted], persist: false));
          appBeamer.currentState!.routerDelegate.beamBack();
        },
        account: currentAccount);
  }

  Widget _accountBin(BuildContext ctx) => BlocProvider<BinBloc<AccountEntity>>(
      create: (ctx) => BinBloc<AccountEntity>(
        initialState: BinLoadInProgress<AccountEntity>(),
        repository: RepositoryProvider.of<AccountsRepository>(ctx),
        entitiesBloc: BlocProvider.of<AccountsBloc>(ctx),
      )..add(BinLoaded<AccountEntity>()),
      child: BinScreen<AccountEntity>(typeIcon: Icons.folder_shared_rounded));

  Widget _box(BuildContext ctx) => MultiBlocProvider(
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
      ], child: HomeScreen(NavigationCubit())));

  Widget _collection(BuildContext ctx, int id) =>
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

  Widget _flashcards(BuildContext ctx) =>
      FlashcardScreen();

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
        appBeamer.currentState!.routerDelegate.beamBack();
      });

  Widget _verseEdit(BuildContext ctx, Verse verse) => EditVerseScreen(
      onSave: (context, verse) async {
        await RepositoryProvider.of<VersesRepository>(ctx).update(verse);
        BlocProvider.of<VersesBloc>(ctx)
            .add(EntitiesUpdated<Verse>([verse], persist: false));
        flashcardBloc.add(FlashcardVerseUpdated(verse));
        appBeamer.currentState!.routerDelegate.beamBack();
      },
      verse: verse);

  Widget _verseBin(BuildContext ctx, Account account) =>
      BlocProvider<BinBloc<VerseEntity>>(
          create: (context) => BinBloc<VerseEntity>(
            initialState: BinLoadInProgress<VerseEntity>(),
            repository: RepositoryProvider.of<VersesRepository>(context),
            entitiesBloc: BlocProvider.of<VersesBloc>(context),
          )..add(BinLoaded<VerseEntity>(account: account)),
          child: BinScreen<VerseEntity>(typeIcon: Icons.menu_book_rounded));
}
