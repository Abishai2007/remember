import 'app_route_path.dart';

abstract class SimplePath extends AppRoutePath {
  static const String name = '';

  SimplePath();

  SimplePath.fromUri(Uri uri) {
    if (!matches(uri)) {
      throw InvalidPathException('Invalid ${runtimeType.toString().toLowerCase()} path: ${uri.path}');
    }
  }

  static bool matches(Uri uri) {
    return uri.pathSegments.isNotEmpty && uri.pathSegments.first == name;
  }

  @override
  String get segment => (runtimeType as dynamic).name;

  @override
  String toString() => '/$segment';
}

class ScoresPath extends SimplePath {
  static const String name = 'scores';

  ScoresPath() : super();
  ScoresPath.fromUri(Uri uri) : super.fromUri(uri);

  static bool matches(Uri uri) => SimplePath.matches(uri);
}

class StylesPath extends SimplePath {
  static const String name = 'reset-password';

  StylesPath() : super();
  StylesPath.fromUri(Uri uri) : super.fromUri(uri);

  static bool matches(Uri uri) => SimplePath.matches(uri);
}

class VerseBinPath extends SimplePath {
  static const String name = 'bin';

  VerseBinPath() : super();
  VerseBinPath.fromUri(Uri uri) : super.fromUri(uri);

  static bool matches(Uri uri) => SimplePath.matches(uri);
}

class AccountBinPath extends SimplePath {
  static const String name = 'account-bin';

  AccountBinPath() : super();
  AccountBinPath.fromUri(Uri uri) : super.fromUri(uri);

  static bool matches(Uri uri) => SimplePath.matches(uri);
}



