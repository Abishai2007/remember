import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/filtered_verses/filtered_verses.dart';
import 'package:remem_me/widgets/widgets.dart';

import '../localization.dart';

class FilterButton extends StatelessWidget {
  final bool visible;

  FilterButton({this.visible, Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final defaultStyle = Theme.of(context).textTheme.bodyText2;
    final activeStyle = Theme.of(context)
        .textTheme
        .bodyText2
        .copyWith(color: Theme.of(context).accentColor);
    return BlocBuilder<FilteredVersesBloc, FilteredVersesState>(
        builder: (context, state) {
          final button = _Button(
            onSelected: (filter) {
              BlocProvider.of<FilteredVersesBloc>(context).add(FilterUpdated(filter));
            },
            activeFilter: state is FilteredVersesLoadSuccess
                ? state.activeFilter
                : VisibilityFilter.ALL,
            activeStyle: activeStyle,
            defaultStyle: defaultStyle,
          );
          return AnimatedOpacity(
            opacity: visible ? 1.0 : 0.0,
            duration: Duration(milliseconds: 150),
            child: visible ? button : IgnorePointer(child: button),
          );
        });
  }
}

class _Button extends StatelessWidget {
  const _Button({
    Key key,
    @required this.onSelected,
    @required this.activeFilter,
    @required this.activeStyle,
    @required this.defaultStyle,
  }) : super(key: key);

  final PopupMenuItemSelected<VisibilityFilter> onSelected;
  final VisibilityFilter activeFilter;
  final TextStyle activeStyle;
  final TextStyle defaultStyle;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<VisibilityFilter>(
      key: RememMeKeys.filterButton,
      tooltip: RememMeLocalizations.of(context).filterVerses,
      onSelected: onSelected,
      itemBuilder: (BuildContext context) => <PopupMenuItem<VisibilityFilter>>[
        PopupMenuItem<VisibilityFilter>(
          key: RememMeKeys.allFilter,
          value: VisibilityFilter.ALL,
          child: Text(
            RememMeLocalizations.of(context).showAll,
            style: activeFilter == VisibilityFilter.ALL
                ? activeStyle
                : defaultStyle,
          ),
        ),
        PopupMenuItem<VisibilityFilter>(
          key: RememMeKeys.activeFilter,
          value: VisibilityFilter.ACTIVE,
          child: Text(
            RememMeLocalizations.of(context).showActive,
            style: activeFilter == VisibilityFilter.ACTIVE
                ? activeStyle
                : defaultStyle,
          ),
        ),
        PopupMenuItem<VisibilityFilter>(
          key: RememMeKeys.selectedFilter,
          value: VisibilityFilter.SELECTED,
          child: Text(
            RememMeLocalizations.of(context).showSelected,
            style: activeFilter == VisibilityFilter.SELECTED
                ? activeStyle
                : defaultStyle,
          ),
        ),
      ],
      icon: Icon(Icons.filter_list),
    );
  }
}