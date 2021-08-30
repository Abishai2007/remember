import 'package:beamer/beamer.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/screens/base_screen.dart';

import '../screens/screens.dart';

class AuthLocation extends BeamLocation<BeamState> {
  static const start = '/start';
  static const home = '/';

  AuthLocation(RouteInformation routeInformation) : super(routeInformation);

  @override
  List<String> get pathPatterns => ['/*'];

  @override
  List<BeamPage> buildPages(BuildContext ctx, BeamState state) {
    return [
      if (state.uri.pathSegments.contains(start.substring(1)))
        BeamPage(
          key: ValueKey(start),
          title: 'Start',
          child: StartScreen(),
        ),
      if (!state.uri.pathSegments.contains(start.substring(1)))
        BeamPage(
          key: ValueKey(home),
          title: 'Home',
          child: BaseScreen(),
        ),
    ];
  }

}
