import 'dart:async';
import 'dart:core';

import 'models/tag.dart';



/// A class that Loads and Persists tags. The data layer of the app.
///
/// How and where it stores the entities should defined in a concrete
/// implementation, such as tags_repository_simple or tags_repository_web.
///
/// The domain layer should depend on this abstract class, and each app can
/// inject the correct implementation depending on the environment, such as
/// web or Flutter.
abstract class TagsRepository {
  /// Loads tags first from File storage. If they don't exist or encounter an
  /// error, it attempts to load the Tags from a Web Client.
  Future<List<Tag>> loadTags();

  // Persists tags to local disk and the web
  Future saveTags(List<Tag> tags);
}
