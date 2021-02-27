import 'package:collections/collections.dart';
import 'package:flutter/material.dart';

class QueryBar extends StatefulWidget implements PreferredSizeWidget {
  final Size preferredSize = Size.fromHeight(48.0);

  @override
  State<StatefulWidget> createState() {
    return _QueryBarState();
  }
}

class _QueryBarState extends State<QueryBar> {
  static final _fieldKeySearch = GlobalKey<FormFieldState>();
  static final _fieldKeyLanguage = GlobalKey<FormFieldState>();
  static final _fieldKeyOrder = GlobalKey<FormFieldState>();
  final query = Query(language: 'en', order: 'by Relevance');

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(
          child: TextField(
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                  hintText: 'Search',
                  border: InputBorder.none))),
      Expanded(
          child: DropdownButton<String>(
        value: query.language,
        underline: SizedBox.shrink(),
        onChanged: (String newValue) {
          setState(() {
            // query.language = newValue;
          });
        },
        items: <String>['en', 'de', 'fr', 'es']
            .map<DropdownMenuItem<String>>((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(value),
          );
        }).toList(),
      )),
      Expanded(
          child: DropdownButton<String>(
        value: query.order,
        icon: Icon(Icons.arrow_downward),
        underline: Container(
          height: 2,
          color: Colors.white70,
        ),
        onChanged: (String newValue) {
          setState(() {
            // query.language = newValue;
          });
        },
        items: <String>['by Relevance', 'by Downloads', 'by Title', 'by Date']
            .map<DropdownMenuItem<String>>((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(value),
          );
        }).toList(),
      )),
    ]);
  }
}
