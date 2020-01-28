import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/bloc/verse_list_bloc.dart';
import 'package:remem_me/l10n.dart';

class TabWidget extends StatelessWidget {
  TabWidget({this.tab, this.iconData, this.text, this.isSelected});

  final ListTab tab;
  final IconData iconData;
  final String text;
  final bool isSelected;

  @override
  Widget build(BuildContext ctx) {
    final prefs = Provider.of<PreferenceBloc>(ctx);
    final bloc = Provider.of<OverviewBloc>(ctx);
    return Tab(
      child: isSelected
          ? StreamBuilder<ListOrder>(
              stream: prefs.order$(tab),
              builder: (context, snapshot) => PopupMenuButton<ListOrder>(
                  onSelected: (order) async {
                    await prefs.updateOrder(tab, order);
                    bloc.fetchVerses();
                  },
                  itemBuilder: (BuildContext context) => ListOrder.values
                      .map((order) => CheckedPopupMenuItem<ListOrder>(
                          value: order,
                          checked: snapshot.data == order,
                          child: Text(
                              L10ns.of(context).translate(order.toString()))))
                      .toList(),
                  child: _content()))
          : _content(),
    );
  }

  Widget _content() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        Text(text.toUpperCase(),
            style: TextStyle(fontWeight: FontWeight.w300, fontSize: 10.0)),
        Container(
          margin: EdgeInsets.only(bottom: 2.0, top: 2.0),
          child: Icon(iconData),
        )
      ],
    );
  }
}
