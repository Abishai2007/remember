import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/routers/routers.dart';
import 'package:repository/repository.dart';

import '../models/models.dart';
import '../paths/paths.dart';

class AppRouteInformationParser extends RouteInformationParser<AppRoutePath> {
  static final _log = Logger('AppRouteInformationParser');

  @override
  Future<AppRoutePath> parseRouteInformation(
      RouteInformation routeInformation) async {
    final uri = routeInformation.uri;
    try {
      _log.fine('parseRouteInformation $uri');
      if (ResetPasswordPath.matches(uri)) {
        return ResetPasswordPath.fromUri(uri);
      } else if (StartPath.matches(uri)) {
        return StartPath.fromUri(uri);
      } else if (HomePath.matches(uri)) {
        return HomePath.fromUri(uri);
      } else if (CollectionsPath.matches(uri)) {
        return CollectionsPath.fromUri(uri);
      } else if (TagsPath.matches(uri)) {
        return TagsPath.fromUri(uri);
      } else if (SimplePath.matches(uri)) {
        return SimplePath.fromUri(uri);
      } else if (SettingsPath.matches(uri)) {
        return SettingsPath.fromUri(uri);
      }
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
