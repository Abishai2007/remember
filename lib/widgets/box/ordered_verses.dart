import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/ordered_verses/ordered_verses.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/widget_keys.dart';
import 'package:remem_me/widgets/widgets.dart';

class OrderedVerses extends StatelessWidget {
  OrderedVerses({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        final orderedVersesState = context.watch<OrderedVersesBloc>().state;
        if (orderedVersesState is OrderInProgress) {
          return LoadingIndicator();
        } else if (orderedVersesState is OrderSuccess) {
          return Stack(children: [
            VersesList(
              verses: orderedVersesState.verses,
              createTile: (verse) => SelectableVerseTile(verse)),
            if (orderedVersesState.isUpdating) LoadingIndicator(),
          ]);
        } else {
          return Container(key: RememMeKeys.filteredVersesEmptyContainer);
        }
      },
    );
  }
}
