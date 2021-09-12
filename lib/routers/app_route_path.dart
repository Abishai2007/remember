abstract class AppRoutePath {}

class AccountPath extends AppRoutePath {}

class CollectionsPath extends AppRoutePath {
  int? id;
  CollectionsPath({this.id});
}

class HomePath extends AppRoutePath {}

class TagsPath extends AppRoutePath {}

class ScoresPath extends AppRoutePath {}

