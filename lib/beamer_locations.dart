import 'package:beamer/beamer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'blocs/blocs.dart';
import 'models/collections/query.dart';
import 'screens/screens.dart';
import 'services/collection_service.dart';
import 'utils/build_context.dart';

class BeamerLocations extends BeamLocation<BeamState> {
  static const start = 'start';
  static const home = 'verses';
  static const addVerse = 'verse-add';
  static const editVerse = 'verse-edit';
  static const verseBin = 'verse-bin';
  static const addAccount = 'account-add';
  static const editAccount = 'account-edit';
  static const accountBin = 'account-bin';
  static const scores = 'scores';
  static const tags = 'tags';
  static const tagBin = 'tag-bin';
  static const decks = 'decks';
  static const flashcards = 'flashcards';
  static const collections = 'collections';
  static const collection = 'collection';
  static const styles = 'styles';
  static const study = 'study';
  static const registerSuccess = 'register-success';
  static const registerError = 'register-error';
  static const resetPassword = 'reset-password';

  BeamerLocations(RouteInformation routeInformation) : super(routeInformation);

  @override
  List<String> get pathBlueprints =>
      [start, home, collections].map((path) => '/$path').toList();

  @override
  List<BeamPage> buildPages(BuildContext ctx, BeamState state) {
    return [
      if (state.uri.pathSegments.contains(start))
        BeamPage(
          key: ValueKey(start),
          title: 'Start',
          child: StartScreen(),
        ),
      if (state.uri.pathSegments.contains(home))
        BeamPage(
          key: ValueKey(home),
          title: 'Verses',
          child: _home(ctx),
        ),
      if (state.uri.pathSegments.contains(collections))
        BeamPage(
          key: ValueKey(collections),
          title: 'Collections',
          child: _collections(ctx),
        ),
    ];
  }


  Widget _collections(BuildContext ctx)  => BlocProvider<CollectionsBloc>(
            create: (ctx) {
              return CollectionsBloc(CollectionService(http.Client()))
                ..add(CollectionsInitiated(Query(
                    language: currentAccount(ctx)?.language != null
                        ? currentAccount(ctx)?.language.substring(0, 2)
                        : null)));  // todo: improve for Chinese
            },
            child: CollectionsScreen());


  Widget _home(BuildContext ctx) => MultiBlocProvider(
        providers: [
          BlocProvider<FilteredVersesBloc>(
              create: (ctx) => FilteredVersesBloc(
                  versesBloc: BlocProvider.of<TaggedVersesBloc>(ctx))),
          BlocProvider<TabBloc>(create: (context) => TabBloc()),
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
          ],
          child: HomeScreen(),
        ),
      );
}
