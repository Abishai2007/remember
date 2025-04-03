import 'app_route_path.dart';

class SharePath extends AppRoutePath {
  static final String name = 'share';
  final int id;

  const SharePath(this.id);

  factory SharePath.fromUri(Uri uri) {
    if (matches(uri)) return SharePath(int.parse(uri.pathSegments[1]));
    throw InvalidPathException('Invalid share path: ${uri.path}');
  }

  static bool matches(Uri uri) {
    return uri.pathSegments.length == 2 &&
        uri.pathSegments[0] == name &&
        int.tryParse(uri.pathSegments[1]) != null;
  }

  @override
  List<Object?> get props => [id];

  @override
  String get segment => id.toString();

  @override
  String toString() => '$name/$segment';
}
