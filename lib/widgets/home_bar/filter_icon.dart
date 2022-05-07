import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/utils/color.dart';
import 'package:repository/repository.dart';

import '../../blocs/blocs.dart';

class FilterIcon extends StatelessWidget {

  @override
  Widget build(BuildContext ctx) {
    return Builder(builder: (context) {
      final filteredState = context.watch<FilteredVersesBloc>().state;
      final tagsState = context.watch<TagsBloc>().state;
      return _anyIncluded(filteredState, tagsState)
          ? _iconIncluded(ctx)
          : _anyExcluded(filteredState, tagsState)
              ? _iconExcluded(ctx)
              : _iconDefault(ctx);
    });
  }

  bool _anyIncluded(
      FilteredVersesState filteredState, EntitiesState<TagEntity> tagsState) {
    if (filteredState is FilteredVersesLoadSuccess &&
        filteredState.activeFilter?.reviewedToday == true) return true;
    if (tagsState is EntitiesLoadSuccess<TagEntity> &&
        tagsState.entities.any((tag) => tag.included == true)) return true;
    return false;
  }

  bool _anyExcluded(
      FilteredVersesState filteredState, EntitiesState<TagEntity> tagsState) {
    if (filteredState is FilteredVersesLoadSuccess &&
        filteredState.activeFilter?.reviewedToday == false) return true;
    if (tagsState is EntitiesLoadSuccess<TagEntity> &&
        tagsState.entities.any((tag) => tag.included == false)) return true;
    return false;
  }

  Icon _iconDefault(BuildContext ctx) {
    return Icon(Icons.visibility_outlined);
  }

  Icon _iconExcluded(BuildContext ctx) {
    return Icon(Icons.visibility_off_outlined,
        color: AppColorScheme.appBar.secondary);
  }

  Icon _iconIncluded(BuildContext ctx) {
    return Icon(Icons.visibility, color: AppColorScheme.appBar.secondary);
  }
}
