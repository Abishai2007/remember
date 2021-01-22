// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'package:flutter/widgets.dart';

class ArchSampleKeys {
  // Home Screens
  static const homeScreen = Key('__homeScreen__');
  static const addVerseFab = Key('__addVerseFab__');
  static const snackbar = Key('__snackbar__');
  static Key snackbarAction(int id) => Key('__snackbar_action_${id}__');

  // Verses
  static const verseList = Key('__verseList__');
  static const versesLoading = Key('__versesLoading__');
  static final verseItem = (int id) => Key('VerseItem__${id}');
  static final verseItemCheckbox =
      (int id) => Key('VerseItem__${id}__Checkbox');
  static final verseItemReference = (int id) => Key('VerseItem__${id}__Reference');
  static final verseItemPassage = (int id) => Key('VerseItem__${id}__Passage');

  // Tabs
  static const tabs = Key('__tabs__');
  static const verseTab = Key('__verseTab__');
  static const scoresTab = Key('__scoresTab__');

  // Extra Actions
  static const extraActionsButton = Key('__extraActionsButton__');
  static const toggleAll = Key('__markAllDone__');
  static const clearDue = Key('__clearDue__');

  // Filters
  static const filterButton = Key('__filterButton__');
  static const allFilter = Key('__allFilter__');
  static const activeFilter = Key('__activeFilter__');
  static const dueFilter = Key('__dueFilter__');

  // Scores
  static const scoresCounter = Key('__scoresCounter__');
  static const scoresLoading = Key('__scoresLoading__');
  static const scoresNumActive = Key('__scoresActiveItems__');
  static const scoresNumDue = Key('__scoresDueItems__');

  // Details Screen
  static const editVerseFab = Key('__editVerseFab__');
  static const deleteVerseButton = Key('__deleteVerseFab__');
  static const verseDetailsScreen = Key('__verseDetailsScreen__');
  static final detailsVerseItemCheckbox = Key('DetailsVerse__Checkbox');
  static final detailsVerseItemReference = Key('DetailsVerse__Reference');
  static final detailsVerseItemPassage = Key('DetailsVerse__Passage');

  // Add Screen
  static const addVerseScreen = Key('__addVerseScreen__');
  static const saveNewVerse = Key('__saveNewVerse__');
  static const referenceField = Key('__referenceField__');
  static const passageField = Key('__passageField__');
  static const topicField = Key('__topicField__');
  static const sourceField = Key('__sourceField__');

  // Edit Screen
  static const editVerseScreen = Key('__editVerseScreen__');
  static const saveVerseFab = Key('__saveVerseFab__');
}
