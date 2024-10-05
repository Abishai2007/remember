import '../models/models.dart';
import 'app_route_path.dart';

enum CollectionActivity { imported, publish, flashcard, study }
// todo: remove imported; published as selectable filter button (amber when activated)

class CollectionsPath extends ChildPath {
  static final String name = 'collections';

  CollectionsPath();

  CollectionsPath.fromUri(Uri uri) {
    if (uri.pathSegments.isEmpty || uri.pathSegments[0] != 'collections') {
      throw InvalidPathException('Invalid collections path: ${uri.path}');
    }
  }

  static bool matches(Uri uri) {
    return uri.pathSegments.isNotEmpty && uri.pathSegments.first == name;
  }

  @override
  String get segment => name;

  @override
  AppRoutePath get parent => HomePath(VerseBox.NEW); // todo: box-neutral call

  @override
  String toString() => '/$segment';
}

class CollectionDetailPath extends CollectionsPath {
  final int id;

  CollectionDetailPath({required this.id});

  CollectionDetailPath.fromUri(Uri uri)
      : id = int.parse(uri.pathSegments[1]),
        super.fromUri(uri);

  @override
  List<Object?> get props => [id];

  @override
  String get segment => id.toString();

  @override
  AppRoutePath get parent => CollectionsPath();

  @override
  String toString() => '${parent.toString()}/$segment';
}

class CollectionFlashcardPath extends CollectionDetailPath {
  final int verseId;

  CollectionFlashcardPath({required super.id, required this.verseId});

  CollectionFlashcardPath.fromUri(Uri uri)
      : verseId = int.parse(uri.pathSegments[2]),
        super.fromUri(uri);

  @override
  List<Object?> get props => [id, verseId];

  @override
  String get segment => verseId.toString();

  @override
  AppRoutePath get parent => CollectionDetailPath(id: id);

  AppRoutePath get study => CollectionStudyPath(id: id, verseId: verseId);

  CollectionFlashcardPath copyWith({
    int? id,
    int? verseId,
  }) {
    return CollectionFlashcardPath(
      id: id ?? this.id,
      verseId: verseId ?? this.verseId,
    );
  }

  @override
  String toString() => '${parent.toString()}/$segment';
}

class CollectionStudyPath extends CollectionFlashcardPath {
  CollectionStudyPath({required super.id, required super.verseId});

  CollectionStudyPath.fromUri(Uri uri) : super.fromUri(uri);

  @override
  List<Object?> get props => [id, verseId];

  @override
  String get segment => 'study';

  @override
  AppRoutePath get parent => CollectionFlashcardPath(id: id, verseId: verseId);

  @override
  String toString() => '${parent.toString()}/$segment';
}
