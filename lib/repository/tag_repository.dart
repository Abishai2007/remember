import 'package:remem_me/database/dao/tags_dao.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/repository/entity_repository.dart';

/// Proxy bridge between different data sources
class TagRepository extends EntityRepository<TagsDao, Tag> {
  TagRepository._constructor() : super(TagsDao(UserDatabase()));
  static final TagRepository _instance = TagRepository._constructor();
  static TagRepository get instance => _instance;

  Future<List<Tag>> Function(String) get list => dao.getTags;

  Future<List<Tag>> listWithSize(String deckId) => dao.getTagsWithSize(deckId);

  Future<List<String>> Function(String) get tagsOfVerse => dao.getTagsOfVerse;

  Future<void> Function(List<String>, List<String>) get attachTags => dao.attachTags;

  Future<void> Function(List<String>, String) get removeTag => dao.removeTag;

  Future<bool> Function(List<String>, String) get eachHasTag => dao.eachHasTag;

  Future<List<String>> Function(List<String>) get selectedTags => dao.selectedTags;
}

