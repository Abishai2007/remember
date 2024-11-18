import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:logging/logging.dart';

import '../blocs/navigation/navigation_cubit.dart';
import '../paths/paths.dart';

class AppRouteInformationParser extends RouteInformationParser<AppRoutePath> {
  static final _log = Logger('AppRouteInformationParser');

  @override
  Future<AppRoutePath> parseRouteInformation(
      RouteInformation routeInformation) async {
    final uri = routeInformation.uri;
    try {
      _log.fine('parseRouteInformation $uri');

      // Ignore home widget launches
      if (uri.scheme == 'app') {
        _log.fine('Ignoring home widget launch: $uri');
        return I<NavigationCubit>().state;
      }

      if (StartBasePath.matches(uri)) return I<NavigationCubit>().state;
      if (StartPath.matches(uri)) return StartPath.fromUri(uri);
      if (HomePath.matches(uri)) return HomePath.fromUri(uri);
      if (CollectionsPath.matches(uri)) return CollectionsPath.fromUri(uri);
      if (TagsPath.matches(uri)) return TagsPath.fromUri(uri);
      if (SimplePath.matches(uri)) return SimplePath.fromUri(uri);
      if (SettingsPath.matches(uri)) return SettingsPath.fromUri(uri);
    } on InvalidPathException catch (e) {
      _log.info(e.message);
    }
    return StartBasePath();
  }

  @override
  RouteInformation restoreRouteInformation(AppRoutePath configuration) {
    _log.fine('restoreRouteInformation $configuration');
    if(configuration is StartPath) return RouteInformation(uri: Uri.parse('/'));
    return RouteInformation(uri: Uri.parse(configuration.toString()));
  }
}
