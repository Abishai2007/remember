import 'paths.dart';

class SharePath extends AppRoutePath {
  static final String name = 'share';
  final int verseId;

  const SharePath({required this.verseId});

  SharePath.fromUri(Uri uri) : verseId = int.parse(uri.pathSegments[1]);

  static bool matches(Uri uri) {
    return uri.pathSegments.length > 1 &&
        uri.pathSegments[0] == name &&
        int.tryParse(uri.pathSegments[1]) != null;
  }

  @override
  List<Object?> get props => [verseId];

  @override
  String get segment => '$name/$verseId';

  AppRoutePath get study => ShareStudyPath(verseId: verseId);

  SharePath copyWith({
    int? verseId,
  }) {
    return SharePath(
      verseId: verseId ?? this.verseId,
    );
  }

  @override
  String toString() => '/$segment';
}

class ShareStudyPath extends SharePath implements ChildPath {
  static final String name = 'study';

  const ShareStudyPath({required super.verseId});

  ShareStudyPath.fromUri(super.uri) : super.fromUri();

  static bool matches(Uri uri) {
    return SharePath.matches(uri) &&
        uri.pathSegments.length > 2 &&
        uri.pathSegments[2] == name;
  }

  @override
  String get segment => name;

  @override
  AppRoutePath get parent => SharePath(verseId: verseId);

  @override
  String toString() => '${parent.toString()}/$segment';
}
