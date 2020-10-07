import 'package:flutter/material.dart';
import 'package:remem_me/widgets/widgets.dart';

import '../l10n.dart';

class ScoresScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {

        return Scaffold(
          appBar: AppBar(
            title: Text(L10ns.of(context).t8('scores')),
          ),
          body: Scores(),
        );
  }
}