import 'package:flutter/material.dart';
import 'package:remem_me/bloc/verse_list_bloc.dart';

import '../l10n.dart';

class TabWidget extends StatelessWidget {
  TabWidget({this.tab, this.iconData, this.text, this.isSelected});
  final ListTab tab;
  final IconData iconData;
  final String text;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: isSelected ?
      PopupMenuButton<ListOrder>(
          itemBuilder: (BuildContext ctx) =>
          <PopupMenuEntry<ListOrder>>[
            // todo: use https://api.flutter.dev/flutter/material/CheckedPopupMenuItem-class.html
            PopupMenuItem<ListOrder>(
              value: ListOrder.ALPHABETICAL,
              child: Text(L10ns.of(ctx).translate('ListOrder.ALPHABETICAL')),
            ),
            const PopupMenuItem<ListOrder>(
              value: ListOrder.BIBLICAL,
              child: Text('Being a lot smarter'),
            ),
            const PopupMenuItem<ListOrder>(
              value: ListOrder.CHRONOLOGICAL,
              child: Text('Being a self-starter'),
            ),
            const PopupMenuItem<ListOrder>(
              value: ListOrder.RANDOM,
              child: Text('Placed in charge of trading charter'),
            ),
          ],
          child: _content()) :
      _content(),
    );
  }

  Widget _content() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        Text(text.toUpperCase(),
            style: TextStyle(
                fontWeight: FontWeight.w300, fontSize: 10.0)),
        Container(
          margin: EdgeInsets.only(bottom: 2.0, top: 2.0),
          child: Icon(iconData),
        )
      ],
    );
  }

}