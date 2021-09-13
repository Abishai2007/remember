import 'package:beamer/beamer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/bin/bin.dart';
import 'package:remem_me/blocs/study/study.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/screens/bin_screen.dart';
import 'package:remem_me/screens/flashcard_screen.dart';
import 'package:repository_core/repository_core.dart';

import '../blocs/blocs.dart';
import '../screens/screens.dart';
import 'beamer.dart';

class VerseLocation extends BeamLocation<BeamState> {
  static const verses = '/verses';
  static const verseAdd = '/verses/add';
  static const verseBin = '/verses/bin';
  static const flashcards = '/cards';

  VerseLocation(RouteInformation routeInformation) : super(routeInformation);

  @override
  List<String> get pathPatterns => [
        verses,
        '/verses/:activity' // add
            '/cards/:verseId/:activity', // edit, study
      ];

  @override
  List<BeamPage> buildPages(BuildContext ctx, BeamState state) {
    return [
      // Keep home page always in the page stack
      BeamPage(key: ValueKey(verses), title: 'Verses', child: _home(ctx)),

      if (state.uri.pathSegments.contains(flashcards.substring(1)))
        BeamPage(
            key: ValueKey(flashcards),
            title: 'Flashcards',
            child: _flashcards(ctx, data as FlashcardState)),
      if (state.pathParameters['activity'] == 'add')
        BeamPage(
            key: ValueKey(verseAdd), title: 'Add Verse', child: _verseAdd(ctx)),
      if (state.uri.pathSegments.contains(verseBin.substring(1)))
        BeamPage(
            key: ValueKey(verseBin),
            title: 'Verse Bin',
            child: _verseBin(ctx, data as Account)),
      if (state.pathParameters['activity'] == 'edit')
        BeamPage(
            key: ValueKey('verse-${state.pathParameters['verseId']}-edit'),
            title: 'Edit Verse',
            child: _verseEdit(ctx, data as Verse)),
      if (state.pathParameters['activity'] == 'study')
        BeamPage(
            key: ValueKey('verse-${state.pathParameters['verseId']}-study'),
            title: 'Study',
            child: _study(ctx, data as Verse)),
    ];
  }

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
          ], child: HomeScreen(NavigationCubit())));

  Widget _flashcards(BuildContext ctx, FlashcardState flashcardState) =>
      BlocProvider<FlashcardBloc>(
          create: (ctx) => FlashcardBloc(flashcardState,
              versesBloc: BlocProvider.of<VersesBloc>(ctx),
              scoresBloc: BlocProvider.of<ScoresBloc>(ctx),
              versesRepository: RepositoryProvider.of<VersesRepository>(ctx),
              nav: NavigationCubit()),
          child: FlashcardScreen());

  Widget _study(BuildContext ctx, Verse verse) => BlocProvider<StudyBloc>(
      create: (ctx) => StudyBloc()..add(StudyStarted(verse)),
      child: StudyScreen());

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
        appBeamer.currentState!.routerDelegate.beamBack();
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
