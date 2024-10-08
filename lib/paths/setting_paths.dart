import 'app_route_path.dart';

class SettingsPath extends AppRoutePath {
  static const String name = 'settings';

  const SettingsPath();

  factory SettingsPath.fromUri(Uri uri) {
    if (uri.pathSegments.length == 1 && uri.pathSegments[0] == name) {
      return const SettingsPath();
    } else if (AccountCreatePath.matches(uri)) {
      return AccountCreatePath();
    } else if (AccountEditPath.matches(uri)) {
      return AccountEditPath.fromUri(uri);
    }
    throw InvalidPathException('Invalid settings path: ${uri.path}');
  }

  static bool matches(Uri uri) {
    return uri.pathSegments.isNotEmpty && uri.pathSegments.first == name;
  }

  @override
  String get segment => name;

  @override
  String toString() => '/$segment';
}


class AccountCreatePath extends SettingsPath implements ChildPath {
  static const String name = 'account';

  const AccountCreatePath();

  static bool matches(Uri uri) {
    return SettingsPath.matches(uri) && uri.pathSegments[2] == name;
  }

  @override
  String get segment => name;

  @override
  AppRoutePath get parent => SettingsPath();

  @override
  String toString() => '${parent.toString()}/$segment';
}


class AccountEditPath extends AccountCreatePath {
  final int id;

  const AccountEditPath({required this.id});

  AccountEditPath.fromUri(Uri uri) : id = int.parse(uri.pathSegments[3]);

  static bool matches(Uri uri) {
    return AccountCreatePath.matches(uri) &&
        int.tryParse(uri.pathSegments[3]) != null;
  }

  @override
  List<Object?> get props => [id];

  @override
  String toString() => '${parent.toString()}/$segment';
}
