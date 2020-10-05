// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'package:flutter/widgets.dart';

class ArchSampleKeys {
  // Home Screens
  static const homeScreen = Key('__homeScreen__');
  static const addVerseFab = Key('__addVerseFab__');
  static const snackbar = Key('__snackbar__');
  static Key snackbarAction(String id) => Key('__snackbar_action_${id}__');

  // Verses
  static const verseList = Key('__verseList__');
  static const versesLoading = Key('__versesLoading__');
  static final verseItem = (String id) => Key('VerseItem__${id}');
  static final verseItemCheckbox =
      (String id) => Key('VerseItem__${id}__Checkbox');
  static final verseItemTask = (String id) => Key('VerseItem__${id}__Task');
  static final verseItemNote = (String id) => Key('VerseItem__${id}__Note');

  // Tabs
  static const tabs = Key('__tabs__');
  static const verseTab = Key('__verseTab__');
  static const statsTab = Key('__statsTab__');

  // Extra Actions
  static const extraActionsButton = Key('__extraActionsButton__');
  static const toggleAll = Key('__markAllDone__');
  static const clearCompleted = Key('__clearCompleted__');

  // Filters
  static const filterButton = Key('__filterButton__');
  static const allFilter = Key('__allFilter__');
  static const activeFilter = Key('__activeFilter__');
  static const completedFilter = Key('__completedFilter__');

  // Stats
  static const statsCounter = Key('__statsCounter__');
  static const statsLoading = Key('__statsLoading__');
  static const statsNumActive = Key('__statsActiveItems__');
  static const statsNumCompleted = Key('__statsCompletedItems__');

  // Details Screen
  static const editVerseFab = Key('__editVerseFab__');
  static const deleteVerseButton = Key('__deleteVerseFab__');
  static const verseDetailsScreen = Key('__verseDetailsScreen__');
  static final detailsVerseItemCheckbox = Key('DetailsVerse__Checkbox');
  static final detailsVerseItemTask = Key('DetailsVerse__Task');
  static final detailsVerseItemNote = Key('DetailsVerse__Note');

  // Add Screen
  static const addVerseScreen = Key('__addVerseScreen__');
  static const saveNewVerse = Key('__saveNewVerse__');
  static const taskField = Key('__taskField__');
  static const noteField = Key('__noteField__');

  // Edit Screen
  static const editVerseScreen = Key('__editVerseScreen__');
  static const saveVerseFab = Key('__saveVerseFab__');
}
