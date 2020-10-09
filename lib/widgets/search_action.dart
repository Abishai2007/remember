import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/theme.dart';

class SearchAction extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FilteredVersesBloc, FilteredVersesState>(
        builder: (ctx, FilteredVersesState state) {
      if (state is FilteredVersesLoadSuccess) {
        return state.activeFilter.query != null
            ? buildSearchField(state, ctx)
            : buildSearchButton(state, ctx);
      } else {
        return Icon(Icons.search);
      }
    });
  }

  Widget buildSearchButton(FilteredVersesLoadSuccess state, BuildContext ctx) {
    return IconButton(
      icon: Icon(Icons.search),
      onPressed: () {
        final filter =
            VisibilityFilter(tags: state.activeFilter.tags, query: '');
        BlocProvider.of<FilteredVersesBloc>(ctx).add(FilterUpdated(filter));
      },
    );
  }

  Widget buildSearchField(FilteredVersesLoadSuccess state, BuildContext ctx) {
    return Row(
      children: [
        SizedBox(
            width: 200,
            child: Theme(
                data: RememMeTheme.dark,
                child: TextField(
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search',
                    suffixIcon: IconButton(
                        icon: Icon(Icons.clear),
                      onPressed: () {
                        final filter = VisibilityFilter(
                            tags: state.activeFilter.tags, query: null);
                        BlocProvider.of<FilteredVersesBloc>(ctx)
                            .add(FilterUpdated(filter));
                      },
                    ),
                  ),
                  onChanged: (String value) {
                    final filter = VisibilityFilter(
                        tags: state.activeFilter.tags, query: value);
                    BlocProvider.of<FilteredVersesBloc>(ctx)
                        .add(FilterUpdated(filter));
                  },
                )))
      ],
    );
  }
}
