import 'app_route_path.dart';

class HomePath extends AppRoutePath {
  static final String name = 'verses';

  HomePath();

  HomePath.fromUri(Uri uri) {
    if (uri.pathSegments.isEmpty || uri.pathSegments[0] != 'verses') {
      throw InvalidPathException('Invalid home path: ${uri.path}');
    }
  }

  static bool matches(Uri uri) {
    return uri.pathSegments.isNotEmpty && uri.pathSegments.first == name;
  }

  @override
  String get segment => name;

  @override
  String toString() => '/$segment';
}


class HomeCreatePath extends HomePath implements ChildPath {
  static final String name = 'add';
  final String? data;

  HomeCreatePath({this.data});

  HomeCreatePath.fromUri(Uri uri, {this.data})
      : super.fromUri(uri);

  static bool matches(Uri uri) {
    return HomePath.matches(uri) && uri.pathSegments[1] == name;
  }

  @override
  String get segment => name;

  @override
  AppRoutePath get parent => HomePath();

  @override
  String toString() => '${parent.toString()}/$segment';
}


class HomeFlashcardPath extends HomePath implements ChildPath {
  final int id;

  HomeFlashcardPath({required this.id});

  HomeFlashcardPath.fromUri(Uri uri)
      : id = int.parse(uri.pathSegments[1]),
        super.fromUri(uri);

  static bool matches(Uri uri) {
    return HomePath.matches(uri) && int.tryParse(uri.pathSegments[1]) != null;
  }

  @override
  List<Object?> get props => [id];

  @override
  String get segment => id.toString();

  @override
  AppRoutePath get parent => HomePath();

  @override
  String toString() => '${parent.toString()}/$segment';
}


class HomeStudyPath extends HomeFlashcardPath {
  static final String name = 'study';
  HomeStudyPath({required super.id});

  HomeStudyPath.fromUri(Uri uri) : super.fromUri(uri);

  static bool matches(Uri uri) {
    return HomeFlashcardPath.matches(uri) && uri.pathSegments[2] == name;
  }

  @override
  List<Object?> get props => [id];

  @override
  String get segment => name;

  @override
  AppRoutePath get parent => HomeFlashcardPath(id: id);

  @override
  String toString() => '${parent.toString()}/$segment';
}


class HomeEditPath extends HomeFlashcardPath {
  static final String name = 'edit';
  HomeEditPath({required super.id});

  HomeEditPath.fromUri(Uri uri) : super.fromUri(uri);

  static bool matches(Uri uri) {
    return HomeFlashcardPath.matches(uri) && uri.pathSegments[2] == name;
  }

  @override
  List<Object?> get props => [id];

  @override
  String get segment => name;

  @override
  AppRoutePath get parent => HomeFlashcardPath(id: id);

  @override
  String toString() => '${parent.toString()}/$segment';
}

/*class HomePath extends AppRoutePath {
  final VerseBox box;
  final HomeActivity? activity;
  final String? data;

  HomePath(this.box, {this.activity, this.data});

  @override
  List<Object?> get props => [box, activity, data];

  HomePath copyWith({
    VerseBox? box,
    HomeActivity? activity,
    String? data,
    List<String> nullValues = const [],
  }) {
    return HomePath(
      box ?? this.box,
      activity:
      nullValues.contains('activity') ? null : activity ?? this.activity,
      data: nullValues.contains('data') ? null : data ?? this.data,
    );
  }

  @override
  String toString() => 'HomePath { box: $box, activity: $activity, data: $data }';
}

class HomeFlashcardPath extends HomePath {
  final int id;
  final bool? reverse;

  HomeFlashcardPath(super.box,
      {required this.id, this.reverse, super.activity, super.data});

  @override
  List<Object?> get props => super.props + [id];

  @override
  HomeFlashcardPath copyWith({
    VerseBox? box,
    int? id,
    HomeActivity? activity,
    String? data,
    List<String> nullValues = const [],
  }) {
    return HomeFlashcardPath(
      box ?? this.box,
      id: id ?? this.id,
      activity:
      nullValues.contains('activity') ? null : activity ?? this.activity,
      data: nullValues.contains('data') ? null : data ?? this.data,
    );
  }

  @override
  String toString() =>
      'HomeFlashcardPath { box: $box, id: $id, activity: $activity, data: $data }';
}*/
