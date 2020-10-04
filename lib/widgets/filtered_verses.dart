import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/filtered_verses/filtered_verses.dart';
import 'package:remem_me/blocs/verse/verse.dart';
import 'package:remem_me/screens/screens.dart';

import '../localization.dart';
import 'loading_indicator.dart';
import 'remem_me_keys.dart';
import 'widgets.dart';

class FilteredVerses extends StatelessWidget {
  FilteredVerses({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localizations = RememMeLocalizations.of(context);

    return BlocBuilder<FilteredVersesBloc, FilteredVersesState>(
      builder: (context, state) {
        if (state is FilteredVersesLoadInProgress) {
          return LoadingIndicator(key: RememMeKeys.versesLoading);
        } else if (state is FilteredVersesLoadSuccess) {
          final verses = state.filteredVerses;
          return ListView.builder(
            key: RememMeKeys.verseList,
            itemCount: verses.length,
            itemBuilder: (BuildContext context, int index) {
              final verse = verses[index];
              return VerseItem(
                verse: verse,
                onDismissed: (direction) {
                  BlocProvider.of<VersesBloc>(context).add(VerseDeleted(verse));
                  Scaffold.of(context).showSnackBar(DeleteVerseSnackBar(
                    key: RememMeKeys.snackbar,
                    verse: verse,
                    onUndo: () =>
                        BlocProvider.of<VersesBloc>(context).add(VerseAdded(verse)),
                    localizations: localizations,
                  ));
                },
                onTap: () async {
                  final removedVerse = await Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) {
                      return DetailsScreen(id: verse.id);
                    }),
                  );
                  if (removedVerse != null) {
                    Scaffold.of(context).showSnackBar(DeleteVerseSnackBar(
                      key: RememMeKeys.snackbar,
                      verse: verse,
                      onUndo: () => BlocProvider.of<VersesBloc>(context)
                          .add(VerseAdded(verse)),
                      localizations: localizations,
                    ));
                  }
                },
                onCheckboxChanged: (_) {
                  BlocProvider.of<VersesBloc>(context).add(
                    VerseUpdated(verse.copyWith(selected: !verse.selected)),
                  );
                },
              );
            },
          );
        } else {
          return Container(key: RememMeKeys.filteredVersesEmptyContainer);
        }
      },
    );
  }
}