import 'package:flutter/material.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/bloc/verse_list_bloc.dart';
import 'package:remem_me/database/database.dart';
import 'package:rxdart/rxdart.dart';
import 'package:tuple/tuple.dart';

import '../l10n.dart';

/// Dialog for editing the name of a tag
class OrderSelectDialog extends StatelessWidget {
  OrderSelectDialog(this.bloc);

  final OverviewBloc bloc;

  @override
  Widget build(BuildContext ctx) {
    bloc.fetchSelectedTags();

    return StreamBuilder<ListOrder>(
      stream: bloc.order$,
      builder: (BuildContext context,  snapshot) =>
          SimpleDialog(
              children: snapshot.hasData
                  ? _optionList(ctx, snapshot.data)
                  : []), // todo: option to add a new tag
    );
  }

  List<Widget> _optionList(BuildContext ctx, ListOrder selectedOrder) {
    return ListOrder.values
        .map((order) => _option(
            ctx, order, selectedOrder == order))
        .toList();
  }

  Widget _option(BuildContext ctx, ListOrder order, bool isSelected) {
    return CheckboxListTile(
      title: Text(L10ns.of(ctx).translate('$order')),
      value: isSelected,
      onChanged: (bool value) {},
      secondary: const Icon(Icons.label),
    );
  }
}
