import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/theme.dart';

import 'collection.dart';

class QueryBar extends StatelessWidget implements PreferredSizeWidget {
  @override
  final Size preferredSize = const Size.fromHeight(48.0);

  const QueryBar({super.key});

  @override
  Widget build(BuildContext ctx) {
    return Theme(
      data: AppTheme.dark.copyWith(
        iconTheme: Theme.of(ctx).appBarTheme.iconTheme,
      ),
      child: const Padding(
          padding: EdgeInsets.only(left: 16.0, right: 16.0),
          child: Row(children: [
            LanguageSelector(),
            OrderingSelector(),
          ])),
    );
  }
}
