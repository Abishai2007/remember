import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';

class GlobalSearch extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _GlobalSearchState();
  }
}

class _GlobalSearchState extends State<GlobalSearch> {
  static final _fieldKeySearch = GlobalKey<FormFieldState>();
  var search = '';

  @override
  Widget build(BuildContext ctx) {
    return Expanded(
        child: Row(children: [
      Icon(
        Icons.search_rounded,
        color: Theme.of(ctx).textTheme.caption.color,
      ),
      SizedBox(width: 8.0),
      Expanded(child: BlocBuilder<CollectionsBloc, CollectionsState>(
          builder: (BuildContext ctx, CollectionsState state) {
        return TextField(
          key: _fieldKeySearch,
          decoration:
              InputDecoration(hintText: 'Search', border: InputBorder.none),
          onChanged: (String value) {
            setState(() {
              search = value;
              BlocProvider.of<CollectionsBloc>(ctx)
                  .add(CollectionsInitiated(state.query.copyWith(search: search)));
            });
          },
        );
      }))
    ]));
  }
}
