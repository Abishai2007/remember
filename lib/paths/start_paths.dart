import 'package:app_core/app_core.dart';
import 'package:repository/repository.dart';

import 'app_route_path.dart';

abstract class StartPath extends AppRoutePath {
  static const String name = '';

  StartPath();

  factory StartPath.fromUri(Uri uri) {
    if (StartBasePath.matches(uri)) {
      return LoginPath.fromUri(uri);
    } else if (RegisterSuccessPath.matches(uri)) {
      I<UserBloc>().add(const Activated());
      return RegisterSuccessPath.fromUri(uri); // todo: rewrite url
    } else if (RegisterErrorPath.matches(uri)) {
      I<UserBloc>().add(const ActivateFailed());
      return RegisterErrorPath.fromUri(uri); // todo: rewrite url
    } else if (LoginPath.matches(uri)) {
      return LoginPath.fromUri(uri);
    }
    throw InvalidPathException('Invalid start path: ${uri.path}');
  }

  static bool matches(Uri uri) {
    return StartBasePath.matches(uri) ||
        RegisterSuccessPath.matches(uri) ||
        RegisterErrorPath.matches(uri) ||
        LoginPath.matches(uri);
  }

  @override
  String get segment => name;

  @override
  String toString() => '/$segment';
}

class StartBasePath extends StartPath {
  static const String name = '';

  StartBasePath() : super();

  StartBasePath.fromUri(Uri uri);

  static bool matches(Uri uri) => uri.pathSegments.isEmpty;

  @override
  String get segment => name;
}

class RegisterSuccessPath extends StartPath {
  static const String name = 'register-success';

  RegisterSuccessPath() : super();

  RegisterSuccessPath.fromUri(Uri uri);

  static bool matches(Uri uri) =>
      uri.pathSegments.length == 1 && uri.pathSegments[0] == name;

  @override
  String get segment => name;
}

class RegisterErrorPath extends StartPath {
  static const String name = 'register-error';

  RegisterErrorPath() : super();

  RegisterErrorPath.fromUri(Uri uri);

  static bool matches(Uri uri) =>
      uri.pathSegments.length == 1 && uri.pathSegments[0] == name;

  @override
  String get segment => name;
}

class LoginPath extends StartPath {
  static const String name = 'login';

  final String redirectTo;

  LoginPath({this.redirectTo = '/verses'}) : super();

  LoginPath.fromUri(Uri uri, {this.redirectTo = '/verses'});

  static bool matches(Uri uri) =>
      uri.pathSegments.length == 1 && uri.pathSegments[0] == name;

  @override
  String get segment => name;
}
