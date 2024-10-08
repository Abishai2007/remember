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
  static final simplePaths = {
    AccountBinPath(): 'account-bin',
    //RegisterSuccessPath(): 'register-success',
    //RegisterErrorPath(): 'register-error',
    ScoresPath(): 'scores',
    StylesPath(): 'styles',
    VerseBinPath(): 'bin',
  };

  @override
  Future<AppRoutePath> parseRouteInformation(
      RouteInformation routeInformation) async {
    final uri = routeInformation.uri;
    var firstSegment = uri.pathSegments.firstOrNull;
    _log.fine('parseRouteInformation firstSegment: $firstSegment');
    if (simplePaths.values.contains(firstSegment)) {
      return simplePaths.entries
          .firstWhere((entry) => entry.value == firstSegment)
          .key;
    } else if (StartPath.matches(uri)) {
      return StartPath.fromUri(uri);
    } else if (HomePath.matches(uri)) {
      return HomePath.fromUri(uri);
    } else if (CollectionsPath.matches(uri)) {
      return CollectionsPath.fromUri(uri);
    } else if (firstSegment == 'settings') {
      return _settingsPath(uri);
    } else if (firstSegment == 'labels') {
      return _tagsPath(uri);
    }
    throw InvalidPathException('Invalid path: ${uri.path}');
  }

  TagsPath _tagsPath(Uri uri) {
    if (uri.pathSegments.length > 1) {
      return TagsPath(activity: TagActivity.values.byName(uri.pathSegments[1]));
    }
    return TagsPath();
  }

  SettingsPath _settingsPath(Uri uri) {
    if (uri.pathSegments.length > 1 && uri.pathSegments[1] == 'account') {
      if (uri.pathSegments.length > 2) {
        return AccountEditPath(int.parse(uri.pathSegments[2]));
      } else {
        return AccountCreatePath();
      }
    } else {
      return SettingsPath();
    }
  }

  @override
  RouteInformation restoreRouteInformation(AppRoutePath path) {
    _log.fine('restoreRouteInformation $path');
    if (AppRouteInformationParser.simplePaths.keys.contains(path)) {
      return RouteInformation(
          uri: Uri.parse('/${AppRouteInformationParser.simplePaths[path]}'));
    }
    if (path is StartPath) {
      return RouteInformation(uri: Uri.parse('/start'));
    }
    if (path is SettingsPath) {
      final parts = [
        '/settings',
        if (path is AccountCreatePath || path is AccountEditPath) '/account',
        if (path is AccountEditPath) '/${path.id}'
      ];
      return RouteInformation(uri: Uri.parse(parts.join()));
    }
    if (path is CollectionsPath) {
      return RouteInformation(uri: Uri.parse(path.toString()));
    }
    if (path is HomePath) {
      return RouteInformation(uri: Uri.parse(path.toString()));
    }
    if (path is TagsPath) {
      final parts = [
        '/labels',
        if (path.activity != null) '/${path.activity!.name}'
      ];
      return RouteInformation(uri: Uri.parse(parts.join()));
    }
    if (path is ResetPasswordPath) {
      return RouteInformation(uri: Uri.parse(path.toString()));
    }
    return RouteInformation();
  }
}
