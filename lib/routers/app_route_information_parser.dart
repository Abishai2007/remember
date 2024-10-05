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
    } else if (firstSegment == CollectionsPath.name) {
      return _collectionsPath(uri);
    } else if (firstSegment == 'settings') {
      return _settingsPath(uri);
    } else if (firstSegment == 'labels') {
      return _tagsPath(uri);
    } else if (firstSegment == 'register-success') {
      di<UserBloc>().add(const Activated()); // todo: StartBloc
      return AuthPath();
    } else if (firstSegment == 'register-error') {
      di<UserBloc>().add(const ActivateFailed());
      return AuthPath();
    } else if (firstSegment == 'reset-password') {
      return _resetPasswordPath(uri);
    } else {
      return _homePath(uri);
    }
  }

  CollectionsPath _collectionsPath(Uri uri) {
    switch (uri.pathSegments.length) {
      case 1:
        return CollectionsPath.fromUri(uri);
      case 2:
        return CollectionDetailPath.fromUri(uri);
      case 3:
        return CollectionFlashcardPath.fromUri(uri);
      case 4:
          return CollectionStudyPath.fromUri(uri);
      default:
        throw InvalidPathException('Unsupported path structure: ${uri.path}');
    }
  }

  TagsPath _tagsPath(Uri uri) {
    if (uri.pathSegments.length > 1) {
      return TagsPath(activity: TagActivity.values.byName(uri.pathSegments[1]));
    }
    return TagsPath();
  }

  ResetPasswordPath _resetPasswordPath(Uri uri) {
    return ResetPasswordPath(
        uidb64: uri.queryParameters['uidb64']!,
        token: uri.queryParameters['token']!);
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

  HomePath _homePath(Uri uri) {
    final boxString = uri.pathSegments.isEmpty
        ? 'due'
        : uri.pathSegments.first.toLowerCase() == 'verses'
            ? 'all'
            : uri.pathSegments.first;
    final box = VerseBox.values
        .firstWhere((element) => element.name.toLowerCase() == boxString);
    if (uri.pathSegments.length > 1) {
      if (uri.pathSegments[1] == HomeActivity.add.name) {
        return HomePath(box, activity: HomeActivity.add);
      }
      final id = int.parse(uri.pathSegments[1]);
      if (uri.pathSegments.length > 2) {
        return HomeFlashcardPath(box,
            id: id, activity: HomeActivity.values.byName(uri.pathSegments[2]));
      }
      return HomeFlashcardPath(box, id: id);
    }
    final currentPath = di<NavigationCubit>().state;
    // There might be a current HomePath with a shared verse as data
    return currentPath is HomePath &&
            currentPath is! HomeFlashcardPath &&
            currentPath.data != null
        ? currentPath
        : HomePath(box);
  }

  @override
  RouteInformation restoreRouteInformation(AppRoutePath path) {
    if (simplePaths.keys.contains(path)) {
      return RouteInformation(uri: Uri.parse('/${simplePaths[path]}'));
    }
    if (path is AuthPath) {
      return RouteInformation(uri: Uri.parse('/'));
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
      final parts = [
        path.box == VerseBox.ALL
            ? '/verses'
            : '/${path.box.name.toLowerCase()}',
        if (path is HomeFlashcardPath) '/${path.id}',
        if (path.activity != null) '/${path.activity!.name}',
      ];
      return RouteInformation(uri: Uri.parse(parts.join()));
    }
    if (path is TagsPath) {
      final parts = [
        '/labels',
        if (path.activity != null) '/${path.activity!.name}'
      ];
      return RouteInformation(uri: Uri.parse(parts.join()));
    }
    if (path is ResetPasswordPath) {
      final uri = Uri(
          path: 'reset-password',
          queryParameters: {'uidb64': path.uidb64, 'token': path.token});
      return RouteInformation(uri: uri);
    }
    return RouteInformation();
  }
}
