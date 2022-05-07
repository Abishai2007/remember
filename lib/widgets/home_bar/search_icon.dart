import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/utils/color.dart';

import '../../blocs/blocs.dart';

class SearchIcon extends StatelessWidget {

  @override
  Widget build(BuildContext ctx) {
    return Builder(builder: (context) {
      final filteredState = context.watch<FilteredVersesBloc>().state;
      return _hasQuery(filteredState)
          ? _iconHasQuery(ctx) : _iconDefault(ctx);
    });
  }

  bool _hasQuery(
      FilteredVersesState filteredState) {
    if (filteredState is FilteredVersesLoadSuccess &&
        (filteredState.activeFilter?.query.length ?? 0) > 0) return true;
    return false;
  }

  Icon _iconDefault(BuildContext ctx) {
    return Icon(Icons.search_rounded);
  }

  Icon _iconHasQuery(BuildContext ctx) {
    return Icon(Icons.search_rounded, color: AppColorScheme.appBar.secondary);
  }
}
