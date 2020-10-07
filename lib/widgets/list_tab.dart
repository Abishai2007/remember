import 'package:flutter/material.dart';

class ListTab extends StatelessWidget {
  ListTab({this.iconData, this.text});

  final IconData iconData;
  final String text;

  @override
  Widget build(BuildContext ctx) {
    return Tab(
      child: _content(),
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
