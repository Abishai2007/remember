import 'package:beamer/beamer.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/beamer/beamer.dart';
import 'package:remem_me/widgets/navigation/navigation.dart';

class BaseScreen extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    final beamer = GlobalKey<BeamerState>();
    final routerDelegate = BeamerDelegate(
      initialPath: AppLocation.box,
      locationBuilder: (routeInformation, _) => AppLocation(routeInformation),
    );

    return Row(
      children: [
        Expanded(flex: 1, child: NavigationDrawer(beamer: beamer,)),
        Expanded(
          flex: 3,
            child: Beamer(
          key: beamer,
          routerDelegate: routerDelegate,
        ))
      ],
    );
  }
}
