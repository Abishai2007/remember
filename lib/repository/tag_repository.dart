import 'package:moor/moor.dart';
import 'package:remem_me/dao/tags_dao.dart';
import 'package:remem_me/database/database.dart';

/// Proxy bridge between different data sources
class TagRepository {
  TagRepository._constructor();
  static final TagRepository _instance = TagRepository._constructor();
  static TagRepository get instance => _instance;
  final TagsDao dao = TagsDao(UserDatabase());

  Future<List<Tag>> all() => dao.all();

  Future<bool> isEmpty() => dao.isEmpty();

  Future<String> insert(TagsCompanion item) => dao.createEntry(item);

  Future<Tag> read(String id) => dao.readEntry(id);

  Future<bool> update(Insertable<Tag> item, { int modified }) => dao.updateEntry(item);

  Future<int> delete(String id) => dao.deleteEntry(id);

  Future<List<Tag>> Function(String) get list => dao.getTags;

  Future<List<Tag>> listWithSize(String deckId) => dao.getTagsWithSize(deckId);

  Future<List<String>> Function(String) get tagsOfVerse => dao.getTagsOfVerse;

  Future<void> Function(List<String>, List<String>) get attachTags => dao.attachTags;

  Future<void> Function(List<String>, String) get removeTag => dao.removeTag;

  Future<bool> Function(List<String>, String) get eachHasTag => dao.eachHasTag;

  Future<List<String>> Function(List<String>) get selectedTags => dao.selectedTags;
}

