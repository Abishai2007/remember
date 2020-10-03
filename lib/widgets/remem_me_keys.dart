import 'package:flutter/widgets.dart';

class RememMeKeys {
  static final extraActionsPopupMenuButton =
      const Key('__extraActionsPopupMenuButton__');
  static final extraActionsEmptyContainer =
      const Key('__extraActionsEmptyContainer__');
  static final filteredVersesEmptyContainer =
      const Key('__filteredVersesEmptyContainer__');
  static final statsLoadInProgressIndicator =
      const Key('__statsLoadInProgressIndicator__');
  static final emptyStatsContainer = const Key('__emptyStatsContainer__');
  static final emptyDetailsContainer = const Key('__emptyDetailsContainer__');
  static final detailsScreenCheckBox = const Key('__detailsScreenCheckBox__');
  static final addVerseFab = const Key('__addVerseFab__');
  static final filterButton = const Key('__filterButton__');
  static final allFilter = const Key('__allFilter__');
  static final activeFilter = const Key('__activeFilter__');
  static final selectedFilter = const Key('__selectedFilter__');
  static final extraActionsButton = const Key('__extraActionsButton__');
  static final toggleAll = const Key('__toggleAll__');
  static final clearSelected = const Key('__clearSelected__');
  static final tabs = const Key('__tabs__');
  static final verseTab = const Key('__verseTab__');
  static final statsTab = const Key('__statsTab__');
  static final versesLoading = const Key('__versesLoading__');
  static final snackbar = const Key('__snackbar__');
  static final verseList = const Key('__verseList__');
  static final verseItem = (int id) => Key('VerseItem__${id}');
  static final verseItemCheckbox =
      (int id) => Key('VerseItem__${id}__Checkbox');
  static final verseItemTask = (int id) => Key('VerseItem__${id}__Task');
  static final verseItemNote = (int id) => Key('VerseItem__${id}__Note');
}
