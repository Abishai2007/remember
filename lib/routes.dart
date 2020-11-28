// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/ordered_verses/ordered_verses.dart';
import 'package:remem_me/screens/flashcard_screen.dart';
import 'package:remem_me/screens/tags_screen.dart';
import 'package:verses_app_core/verses_app_core.dart';

import 'blocs/blocs.dart';
import 'blocs/entities/entities.dart';
import 'models/models.dart';
import 'screens/screens.dart';
import 'services/score_service.dart';

class RememMeRoutes {
  static const home = '/';
  static const addVerse = '/addVerse';
  static const scores = '/scores';
  static const tags = '/tags';
  static const flashcards = '/flashcards';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    // Getting arguments passed in while calling Navigator.pushNamed
    final args = settings.arguments;

    switch (settings.name) {
      case RememMeRoutes.addVerse:
        return CupertinoPageRoute(builder: (ctx) {
          return AddEditScreen(
            key: ArchSampleKeys.addVerseScreen,
            onSave: (reference, passage) {
              BlocProvider.of<VersesBloc>(ctx).add(
                EntityAdded(Verse(reference, passage)),
              );
            },
            isEditing: false,
          );
        });
      case RememMeRoutes.scores:
        return CupertinoPageRoute(builder: (_) {
          return MultiBlocProvider(
            providers: [
              BlocProvider<FilteredVersesBloc>(
                create: (context) => FilteredVersesBloc(
                  versesBloc: BlocProvider.of<VersesBloc>(context),
                  tagsBloc: BlocProvider.of<TagsBloc>(context),
                ),
              ),
              BlocProvider<ScoresBloc>(
                create: (context) => ScoresBloc(
                    versesBloc: BlocProvider.of<VersesBloc>(context),
                    scoreService: ScoreService()),
              ),
            ],
            child: ScoresScreen(),
          );
        });
      case RememMeRoutes.tags:
        return CupertinoPageRoute(builder: (_) {
          return TagsScreen();
        });
      case RememMeRoutes.flashcards:
        return MaterialPageRoute(builder: (_) {
          return BlocProvider<FlashcardBloc>(
            create: (context) => FlashcardBloc(args,
                versesBloc: BlocProvider.of<VersesBloc>(context)),
            child: FlashcardScreen(),
          );
        });
      case RememMeRoutes.home:
      default:
        return CupertinoPageRoute(builder: (_) {
          return MultiBlocProvider(
            providers: [
              BlocProvider<FilteredVersesBloc>(
                create: (context) => FilteredVersesBloc(
                  versesBloc: BlocProvider.of<VersesBloc>(context),
                  tagsBloc: BlocProvider.of<TagsBloc>(context),
                ),
              ),
              BlocProvider<TabBloc>(
                create: (context) => TabBloc(),
              ),
            ],
            child: MultiBlocProvider(
              providers: [
                BlocProvider<SelectionBloc>(
                  create: (context) => SelectionBloc(
                      tabBloc: BlocProvider.of<TabBloc>(context),
                      versesBloc: BlocProvider.of<VersesBloc>(context)),
                ),
                BlocProvider<OrderedVersesAllBloc>(
                  // todo: inject them only before they're needed
                  create: (context) => OrderedVersesAllBloc(
                    filteredBloc: BlocProvider.of<FilteredVersesBloc>(context),
                  ),
                ),
                BlocProvider<OrderedVersesNewBloc>(
                  create: (context) => OrderedVersesNewBloc(
                    filteredBloc: BlocProvider.of<FilteredVersesBloc>(context),
                  ),
                ),
                BlocProvider<OrderedVersesDueBloc>(
                  create: (context) => OrderedVersesDueBloc(
                    filteredBloc: BlocProvider.of<FilteredVersesBloc>(context),
                  ),
                ),
                BlocProvider<OrderedVersesKnownBloc>(
                  create: (context) => OrderedVersesKnownBloc(
                    filteredBloc: BlocProvider.of<FilteredVersesBloc>(context),
                  ),
                ),
                BlocProvider<ScoresBloc>(
                  create: (context) => ScoresBloc(
                      versesBloc: BlocProvider.of<VersesBloc>(context),
                      scoreService: ScoreService()),
                ),
              ],
              child: HomeScreen(),
            ),
          );
        });
    }
  }
}
