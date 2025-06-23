import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';

import '../../models/models.dart';
import 'filter_toggle.dart';

class SharedToggle extends StatelessWidget {
  final Iterable<Verse> verses;

  const SharedToggle(this.verses, {super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FilteredVersesBloc, FilteredVersesState>(
        builder: (ctx, filteredState) {
      return FilterToggle(
        title: L10n.of(ctx).t8('Filter.shared'),
        filterState: filteredState is FilteredVersesSuccess
            ? filteredState.sharedFilter.shared
            : null,
        items: verses,
        onToggle: (value) {
          BlocProvider.of<FilteredVersesBloc>(ctx)
              .add(SharedFilterUpdated(value));
        },
        onLongPress: (value) {
          BlocProvider.of<FilteredVersesBloc>(ctx)
              .add(SharedFilterUpdated(value));
        },
      );
    });
  }
}
