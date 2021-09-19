

/// This class is not Equatable (unlike other state classes)
/// i.e. instances with the same values are not equal
abstract class AppRoutePath {

  @override
  String toString() => 'AppRoutePath';
}

class AccountCreatePath extends AppRoutePath {}

class AccountEditPath extends AppRoutePath {
  final int id;

  AccountEditPath(this.id);

  @override
  String toString() => 'AccountEditPath { id: $id }';
}
class AccountBinPath extends AppRoutePath {}

class CollectionsPath extends AppRoutePath {
  final int? id;

  CollectionsPath({this.id});

  @override
  String toString() => 'CollectionsPath { id: $id }';
}

class DecksPath extends AppRoutePath {}

class HomePath extends AppRoutePath {
  final int? id;
  final String? activity;

  HomePath({this.id, this.activity});

  @override
  String toString() => 'HomePath { verse: $id, activity: $activity }';
}

class VerseBinPath extends AppRoutePath {}

class RegisterSuccessPath extends AppRoutePath {
}

class RegisterErrorPath extends AppRoutePath {
}

class ResetPasswordPath extends AppRoutePath {
}

class ScoresPath extends AppRoutePath {
}

class StartPath extends AppRoutePath {
}

class TagsPath extends AppRoutePath {
  final String? activity;  // e.g. 'bin'

  TagsPath({this.activity});

  @override
  String toString() => 'TagsPath { activity: $activity }';
}
