import 'paths.dart';

class CollectionsPath extends AppRoutePath {
  static final String name = 'collections';

  const CollectionsPath();

  factory CollectionsPath.fromUri(Uri uri) {
    if (CollectionStudyPath.matches(uri)) {
      return CollectionStudyPath.fromUri(uri);
    } else if (CollectionMetricsPath.matches(uri)) {
      return CollectionMetricsPath.fromUri(uri);
    } else if (CollectionFlashcardPath.matches(uri)) {
      return CollectionFlashcardPath.fromUri(uri);
    } else if (CollectionDetailPath.matches(uri)) {
      return CollectionDetailPath.fromUri(uri);
    } else if (CollectionsPath.matches(uri)) {
      return CollectionsPath();
    }
    throw InvalidPathException('Invalid collections path: ${uri.path}');
  }

  static bool matches(Uri uri) {
    return uri.pathSegments.isNotEmpty && uri.pathSegments.first == name;
  }

  @override
  String get segment => name;

  @override
  String toString() => '/$segment';
}

class CollectionDetailPath extends CollectionsPath implements ChildPath {
  final int id;
  @override
  final AppRoutePath parent;

  const CollectionDetailPath(
      {required this.id, this.parent = const CollectionsPath()});

  CollectionDetailPath.fromUri(Uri uri, {this.parent = const CollectionsPath()})
      : id = int.parse(uri.pathSegments[1]);

  static bool matches(Uri uri) {
    return CollectionsPath.matches(uri) &&
        uri.pathSegments.length > 1 &&
        int.tryParse(uri.pathSegments[1]) != null;
  }

  @override
  List<Object?> get props => [id];

  @override
  String get segment => id.toString();

  @override
  String toString() => '/${CollectionsPath.name}/$segment';
}

class CollectionMetricsPath extends CollectionDetailPath {
  const CollectionMetricsPath({
    required super.id,
    super.parent,
  });

  CollectionMetricsPath.fromUri(Uri uri, {super.parent})
      : super.fromUri(uri);

  static bool matches(Uri uri) {
    return CollectionDetailPath.matches(uri) &&
        uri.pathSegments.length > 2 &&
        uri.pathSegments[2] == 'metrics';
  }

  @override
  String get segment => '$id/metrics';

  @override
  List<Object?> get props => [id, parent];

  @override
  String toString() => '/collections/$id/metrics';
}

class CollectionFlashcardPath extends CollectionDetailPath {
  final int verseId;
  final bool secondary;

  const CollectionFlashcardPath({required super.id, required this.verseId, this.secondary = false});

  CollectionFlashcardPath.fromUri(super.uri)
      : verseId = int.parse(uri.pathSegments[2]),
        secondary = false,
        super.fromUri();

  static bool matches(Uri uri) {
    return CollectionDetailPath.matches(uri) &&
        uri.pathSegments.length > 2 &&
        int.tryParse(uri.pathSegments[2]) != null;
  }

  @override
  List<Object?> get props => [id, verseId, secondary];

  @override
  String get segment => verseId.toString();

  @override
  AppRoutePath get parent => CollectionDetailPath(id: id);

  AppRoutePath get study => CollectionStudyPath(id: id, verseId: verseId);

  CollectionFlashcardPath copyWith({
    int? id,
    int? verseId,
    bool? secondary,
  }) {
    return CollectionFlashcardPath(
      id: id ?? this.id,
      verseId: verseId ?? this.verseId,
      secondary: secondary ?? this.secondary,
    );
  }

  @override
  String toString() => '${parent.toString()}/$segment';
}

class CollectionStudyPath extends CollectionFlashcardPath {
  static final String name = 'study';

  const CollectionStudyPath({required super.id, required super.verseId});

  CollectionStudyPath.fromUri(super.uri) : super.fromUri();

  static bool matches(Uri uri) {
    return CollectionFlashcardPath.matches(uri) &&
        uri.pathSegments.length > 3 &&
        uri.pathSegments[3] == name;
  }

  @override
  List<Object?> get props => [id, verseId];

  @override
  String get segment => name;

  @override
  AppRoutePath get parent => CollectionFlashcardPath(id: id, verseId: verseId);

  @override
  String toString() => '${parent.toString()}/$segment';
}
