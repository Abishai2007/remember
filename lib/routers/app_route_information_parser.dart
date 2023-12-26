import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/routers/routers.dart';

import '../models/models.dart';

class AppRouteInformationParser extends RouteInformationParser<AppRoutePath> {
  static final simplePaths = {
    AccountCreatePath(): 'account-add',
    AccountBinPath(): 'account-bin',
    RegisterSuccessPath(): 'register-success',
    RegisterErrorPath(): 'register-error',
    ScoresPath(): 'scores',
    SettingsPath(): 'settings',
    StylesPath(): 'styles',
    VerseBinPath(): 'bin',
  };

  @override
  Future<AppRoutePath> parseRouteInformation(
      RouteInformation routeInformation) async {
    final uri = routeInformation.uri;
    var firstSegment = uri.pathSegments.firstOrNull;
    if (simplePaths.values.contains(firstSegment)) {
      return simplePaths.entries
          .firstWhere((entry) => entry.value == firstSegment)
          .key;
    } else if (firstSegment == 'collections') {
      return _collectionsPath(uri);
    } else if (firstSegment == 'account-edit') {
      return AccountEditPath(int.parse(uri.pathSegments[1]));
    } else if (firstSegment == 'labels') {
      return _tagsPath(uri);
    } else if (firstSegment == 'reset-password') {
      return _resetPasswordPath(uri);
    } else {
      return _homePath(uri);
    }
  }

  CollectionsPath _collectionsPath(Uri uri) {
    if (uri.pathSegments.length >= 3) {
      return CollectionsPath(
          id: int.parse(uri.pathSegments[1]),
          activity: uri.pathSegments.length == 4
              ? CollectionActivity.study
              : CollectionActivity.flashcard,
          verseId: int.parse(uri.pathSegments[2]));
    } else if (uri.pathSegments.length == 2) {
      try {
        return CollectionsPath(id: int.parse(uri.pathSegments[1]));
      } on FormatException {
        return CollectionsPath(
            activity: CollectionActivity.values.byName(uri.pathSegments[1]));
      }
    }
    return CollectionsPath();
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

  HomePath _homePath(Uri uri) {
    final boxString =
        uri.pathSegments.isEmpty || uri.pathSegments.first.toLowerCase() == 'verses'
            ? 'all'
            : uri.pathSegments.first;
    final box =
        VerseBox.values.firstWhere((element) => element.name.toLowerCase() == boxString);
    if (uri.pathSegments.length > 1) {
      if (uri.pathSegments[1] == HomeActivity.add.name) {
        return HomePath(box,
            activity: HomeActivity.values.byName(uri.pathSegments[1]));
      }
      final id = int.parse(uri.pathSegments[1]);
      if (uri.pathSegments.length > 2) {
        return HomePath(box,
            id: id, activity: HomeActivity.values.byName(uri.pathSegments[2]));
      }
      return HomePath(box, id: id, reviewMode: box == VerseBox.KNOWN ? ReviewMode.inverse : ReviewMode.review);  // todo: set ReviewMode
    }
    final currentPath = di<NavigationCubit>().state;
    // There might be a current HomePath with a shared verse as data
    return currentPath is HomePath &&
            currentPath.id == null &&
            currentPath.data != null
        ? currentPath
        : HomePath(box);
  }

  @override
  RouteInformation restoreRouteInformation(AppRoutePath path) {
    if (simplePaths.keys.contains(path)) {
      return RouteInformation(uri: Uri.parse('/${simplePaths[path]}'));
    }
    if (path is AccountEditPath) {
      return RouteInformation(uri: Uri.parse('/account-edit/${path.id}'));
    }
    if (path is CollectionsPath) {
      final parts = [
        '/collections',
        if (path.id != null)
          '/${path.id}'
        else if (path.activity != null)
          '/${path.activity!.name}',
        if (path.verseId != null) '/${path.verseId}',
        if (path.activity == CollectionActivity.study) '/${path.activity!.name}'
      ];
      return RouteInformation(uri: Uri.parse(parts.join()));
    }
    if (path is HomePath) {
      final parts = [
        path.box == VerseBox.ALL ? '/verses' : '/${path.box.name.toLowerCase()}',
        if (path.id != null) '/${path.id}',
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
