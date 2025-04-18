import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';

import '../../models/verse.dart';
import 'filter_toggle.dart';

class ReviewedTodayToggle extends StatelessWidget {
  final Iterable<Verse> verses;
  const ReviewedTodayToggle(this.verses, {super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FilteredVersesBloc, FilteredVersesState>(
        builder: (ctx, filteredState) {
      final reviewedToday =
          (filteredState as FilteredVersesSuccess).reviewedTodayFilter.reviewedToday;
      return FilterToggle(
        title: L10n.of(ctx).t8('Filter.reviewedToday'),
        filterState: reviewedToday,
        items: verses,
        onToggle: (value) {
          BlocProvider.of<FilteredVersesBloc>(ctx)
              .add(ReviewedTodayFilterUpdated(value));
        },
        onLongPress: (value) {
          BlocProvider.of<FilteredVersesBloc>(ctx)
              .add(ReviewedTodayFilterUpdated(value));
        },
      );
    });
  }
}
