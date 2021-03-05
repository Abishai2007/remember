import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localized_locales/flutter_localized_locales.dart';
import 'package:remem_me/blocs/accounts/accounts.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/l10n.dart';
import 'package:remem_me/models/collections/collections.dart';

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
  var query = Query(language: 'en', order: CollectionOrder.featured);

  @override
  Widget build(BuildContext ctx) {
    // BlocProvider.of<CollectionsBloc>(ctx)
    return Padding(
        padding: EdgeInsets.only(left: 16.0, right: 16.0),
        child: Row(children: [
          Expanded(
              child: Row(children: [
            Icon(
              Icons.search_rounded,
              color: Theme.of(ctx).textTheme.caption.color,
            ),
            SizedBox(width: 8.0),
            Expanded(
                child: TextField(
              key: _fieldKeySearch,
              decoration:
                  InputDecoration(hintText: 'Search', border: InputBorder.none),
              onChanged: (String newValue) {
                setState(() {
                  query = query.copyWith(search: newValue);
                  BlocProvider.of<CollectionsBloc>(ctx)
                      .add(CollectionsInitiated(query));
                });
              },
            )),
          ])),
          Expanded(
              child: Row(children: [
            Icon(
              Icons.language_rounded,
              color: Theme.of(ctx).textTheme.caption.color,
            ),
            SizedBox(width: 8.0),
            Expanded(
                child: DropdownButton<String>(
                    key: _fieldKeyLanguage,
                    value: query.language,
                    underline: SizedBox.shrink(),
                    onChanged: (String newValue) {
                      setState(() {
                        query = query.copyWith(language: newValue);
                        BlocProvider.of<CollectionsBloc>(ctx)
                            .add(CollectionsInitiated(query));
                      });
                    },
                    items: <String>['en', 'de', 'fr', 'es']
                        .map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(LocaleNames.of(context).nameOf(value)),
                      );
                    }).toList()))
          ])),
          Expanded(
              child: Row(children: [
            Icon(
              Icons.sort_rounded,
              color: Theme.of(ctx).textTheme.caption.color,
            ),
            SizedBox(width: 8.0),
            Expanded(
                child: DropdownButton<CollectionOrder>(
              key: _fieldKeyOrder,
              value: query.order,
              underline: SizedBox.shrink(),
              onChanged: (CollectionOrder newValue) {
                setState(() {
                  query = query.copyWith(order: newValue);
                  BlocProvider.of<CollectionsBloc>(ctx)
                      .add(CollectionsInitiated(query));
                });
              },
              items: CollectionOrder.values
                  .map<DropdownMenuItem<CollectionOrder>>(
                      (CollectionOrder value) {
                return DropdownMenuItem<CollectionOrder>(
                  value: value,
                  child: Text(L10ns.of(ctx).t8(value.toString())),
                );
              }).toList(),
            ))
          ])),
        ]));
  }
}
