import 'package:beamer/beamer.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/beamer/beamer.dart';

class BaseScreen extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    final beamerKey = GlobalKey<BeamerState>();
    final routerDelegate = BeamerDelegate(
      initialPath: '/verses',
      locationBuilder: (routeInformation, _) => AppLocation(routeInformation),
    );

    return Row(
      children: [
        Expanded(flex: 1, child: Text('Nav')),
        Expanded(
          flex: 3,
            child: Beamer(
          key: beamerKey,
          routerDelegate: routerDelegate,
        ))
      ],
    );
  }
}
