import 'package:flutter/material.dart';
import 'package:remem_me/routers/routers.dart';

class AppRouteInformationParser extends RouteInformationParser<AppRoutePath> {
  static final simplePaths = {
    AccountPath(): 'account',
    HomePath(): 'verses',
    ScoresPath(): 'scores',
    TagsPath(): 'labels',
    StartPath(): 'start',
    RegisterSuccessPath(): 'register-success',
    RegisterErrorPath(): 'register-error',
    ResetPasswordPath(): 'reset-password',
  };

  @override
  Future<AppRoutePath> parseRouteInformation(
      RouteInformation routeInformation) async {
    final uri = Uri.parse(routeInformation.location ?? '');
    if (uri.pathSegments.isEmpty || uri.pathSegments.first == 'verses') {
      if (uri.pathSegments.length > 1) {
        if (uri.pathSegments[1] == 'add') {
          return HomePath(activity: uri.pathSegments[1]);
        }
        final id = int.parse(uri.pathSegments[1]);
        if (uri.pathSegments.length > 2) {
          return HomePath(id: id, activity: uri.pathSegments[2]);
        }
      }
      return HomePath();
    }

    for (var entry in simplePaths.entries) {
      if (uri.pathSegments.first == entry.value) return entry.key;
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
    if (simplePaths.keys.contains(path)) {
      return RouteInformation(location: '/${simplePaths[path]}');
    }
    if (path is CollectionsPath) {
      final parts = ['/collections', if (path.id != null) '/${path.id}'];
      return RouteInformation(location: parts.join());
    }
    if (path is HomePath) {
      final parts = [
        '/verses',
        if (path.id != null) '/${path.id}',
        if (path.activity != null) '/${path.activity}',
      ];
      return RouteInformation(location: parts.join());
    }
    return RouteInformation();
  }
}
