import 'package:beamer/beamer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import '../blocs/blocs.dart';
import '../models/collections/query.dart';
import '../screens/screens.dart';
import '../services/collection_service.dart';
import '../utils/build_context.dart';

class AppLocation extends BeamLocation<BeamState> {
  static const verseAdd = '/verse-add';
  static const boxes = '/boxes';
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
  static const registerSuccess = '/register-success';
  static const registerError = '/register-error';
  static const resetPassword = '/reset-password';

  AppLocation(RouteInformation routeInformation) : super(routeInformation);

  @override
  List<String> get pathPatterns => [collections, scores, boxes];

  @override
  List<BeamPage> buildPages(BuildContext ctx, BeamState state) {
    return [
      if (state.uri.pathSegments.contains(collections))
        BeamPage(
            key: ValueKey(collections),
            title: 'Collections',
            child: _collections(ctx)),
      if (state.uri.pathSegments.contains(scores))
        BeamPage(key: ValueKey(scores), title: 'Scores', child: _scores(ctx)),
      if (state.uri.pathSegments.contains(boxes))
        BeamPage(
          key: ValueKey(boxes),
          title: 'Boxes',
          child: _boxes(ctx),
        ),
    ];
  }


  Widget _boxes(BuildContext ctx) => MultiBlocProvider(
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
      child: HomeScreen()));


  Widget _collections(BuildContext ctx) => BlocProvider<CollectionsBloc>(
      create: (ctx) {
        return CollectionsBloc(CollectionService(http.Client()))
          ..add(CollectionsInitiated(Query(
              language: currentAccount(ctx)?.language != null
                  ? currentAccount(ctx)?.language.substring(0, 2)
                  : null))); // todo: improve for Chinese
      },
      child: CollectionsScreen());


  Widget _scores(BuildContext ctx) => MultiBlocProvider(providers: [
        BlocProvider<FilteredVersesBloc>(
            create: (ctx) => FilteredVersesBloc(
                  versesBloc: BlocProvider.of<TaggedVersesBloc>(ctx),
                ))
      ], child: ScoresScreen());
}
