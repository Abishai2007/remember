import 'package:flutter/material.dart';
import 'package:remem_me/routers/routers.dart';

class AppRouteInformationParser extends RouteInformationParser<AppRoutePath> {
  @override
  Future<AppRoutePath> parseRouteInformation(
      RouteInformation routeInformation) async {
    final uri = Uri.parse(routeInformation.location ?? '');

    if (uri.pathSegments.isEmpty || uri.pathSegments.first == 'verses') {
      return HomePath();
    }
    if (uri.pathSegments.isNotEmpty && uri.pathSegments.first == 'scores') {
      return ScoresPath();
    }
    if (uri.pathSegments.isNotEmpty && uri.pathSegments.first == 'tags') {
      return TagsPath();
    }
    if (uri.pathSegments.isNotEmpty &&
        uri.pathSegments.first == 'collections') {
      if (uri.pathSegments.length > 1) {
        return CollectionsPath(id: int.parse(uri.pathSegments[1]));
      }
      return CollectionsPath();
    } else {
      return AccountPath();
    }
  }

  @override
  RouteInformation restoreRouteInformation(AppRoutePath path) {
    if (path is HomePath) {
      return RouteInformation(location: '/verses');
    }
    if (path is ScoresPath) {
      return RouteInformation(location: '/scores');
    }
    if (path is TagsPath) {
      return RouteInformation(location: '/labels');
    }
    if (path is CollectionsPath) {
      final parts = ['/collections', if (path.id != null) '/${path.id}'];
      return RouteInformation(location: parts.join());
    }
    if (path is AccountPath) {
      return RouteInformation(location: '/account');
    }
    return RouteInformation();
  }
}
