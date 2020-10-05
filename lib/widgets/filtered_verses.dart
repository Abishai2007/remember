import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:verses_app_core/verses_app_core.dart';
import 'package:flutter_verses/blocs/blocs.dart';
import 'package:flutter_verses/widgets/widgets.dart';
import 'package:flutter_verses/screens/screens.dart';
import 'package:flutter_verses/flutter_verses_keys.dart';

class FilteredVerses extends StatelessWidget {
  FilteredVerses({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localizations = ArchSampleLocalizations.of(context);

    return BlocBuilder<FilteredVersesBloc, FilteredVersesState>(
      builder: (context, state) {
        if (state is FilteredVersesLoadInProgress) {
          return LoadingIndicator(key: ArchSampleKeys.versesLoading);
        } else if (state is FilteredVersesLoadSuccess) {
          final verses = state.filteredVerses;
          return ListView.builder(
            key: ArchSampleKeys.verseList,
            itemCount: verses.length,
            itemBuilder: (BuildContext context, int index) {
              final verse = verses[index];
              return VerseItem(
                verse: verse,
                onDismissed: (direction) {
                  BlocProvider.of<VersesBloc>(context).add(VerseDeleted(verse));
                  Scaffold.of(context).showSnackBar(DeleteVerseSnackBar(
                    key: ArchSampleKeys.snackbar,
                    verse: verse,
                    onUndo: () => BlocProvider.of<VersesBloc>(context)
                        .add(VerseAdded(verse)),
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
                      key: ArchSampleKeys.snackbar,
                      verse: verse,
                      onUndo: () => BlocProvider.of<VersesBloc>(context)
                          .add(VerseAdded(verse)),
                      localizations: localizations,
                    ));
                  }
                },
                onCheckboxChanged: (_) {
                  BlocProvider.of<VersesBloc>(context).add(
                    VerseUpdated(verse.copyWith(complete: !verse.complete)),
                  );
                },
              );
            },
          );
        } else {
          return Container(key: FlutterVersesKeys.filteredVersesEmptyContainer);
        }
      },
    );
  }
}
