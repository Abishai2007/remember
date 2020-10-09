import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/widget_keys.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:verses_app_core/verses_app_core.dart';

class FilteredVerses extends StatelessWidget {
  final BoxTab tab;

  FilteredVerses({Key key, this.tab}) : super(key: key);

  @override
  Widget build(BuildContext context) {

    return BlocBuilder<FilteredVersesBloc, FilteredVersesState>(
      builder: (context, state) {
        if (state is FilteredVersesLoadInProgress) {
          return LoadingIndicator(key: ArchSampleKeys.versesLoading);
        } else if (state is FilteredVersesLoadSuccess) {
          return VersesList(verses: state.boxes[tab]);
        } else {
          return Container(key: RememMeKeys.filteredVersesEmptyContainer);
        }
      },
    );
  }
}

