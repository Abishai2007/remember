import 'package:flutter/material.dart';
import 'package:remem_me/routers/routers.dart';

class AppRouteInformationParser extends RouteInformationParser<AppRoutePath> {

  @override
  Future<AppRoutePath> parseRouteInformation(RouteInformation routeInformation) async {
    final uri = Uri.parse(routeInformation.location ?? '');

    if (uri.pathSegments.isEmpty || uri.pathSegments.first == 'verses') {
      return HomePath();
    } if (uri.pathSegments.isNotEmpty && uri.pathSegments.first == 'scores') {
      return ScoresPath();
    } else {
      return AccountPath();
    }
  }

  @override
  RouteInformation restoreRouteInformation(AppRoutePath configuration) {
    if (configuration is HomePath) {
      return RouteInformation(location: '/verses');
    }
    if (configuration is ScoresPath) {
      return RouteInformation(location: '/scores');
    }
    if (configuration is AccountPath) {
      return RouteInformation(location: '/account');
    }
    return RouteInformation();
  }
}