
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';

import '../widgets.dart';

class SelectionBar extends StatelessWidget {
  const SelectionBar({
    Key key,
  }) : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<SelectionBloc, List<int>>(
        builder: (context, selection) => selection.isEmpty
            ? SizedBox.shrink()
            : AppBar(
          elevation: 0,
          title: Text('${selection.length} selected'),
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () => BlocProvider.of<SelectionBloc>(ctx).add(SelectionUpdated([]))),
          actions: [
            SearchAction(),
            ExtraActions(),
          ],
        ));
  }
}