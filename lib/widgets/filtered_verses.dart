import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/ordered_verses/ordered_verses.dart';
import 'package:remem_me/widget_keys.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:verses_app_core/verses_app_core.dart';

class FilteredVerses extends StatelessWidget {

  FilteredVerses({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {

    return BlocBuilder<OrderedVersesBloc, OrderedVersesState>(
      builder: (context, state) {
        if (state is OrderInProgress) {
          return LoadingIndicator(key: ArchSampleKeys.versesLoading);
        } else if (state is OrderSuccess) {
          return VersesList(verses: state.verses);
        } else {
          return Container(key: RememMeKeys.filteredVersesEmptyContainer);
        }
      },
    );
  }
}

