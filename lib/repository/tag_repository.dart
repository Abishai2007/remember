import 'package:moor/moor.dart';
import 'package:remem_me/dao/tag_dao.dart';
import 'package:remem_me/database/database.dart';

/// Proxy bridge between different data sources
class TagRepository {
  TagRepository._constructor();
  static final TagRepository _instance = TagRepository._constructor();
  static TagRepository get instance => _instance;
  final TagsDao dao = TagsDao(UserDatabase());

  Future<List<Tag>> all() => dao.all();

  Future<bool> isEmpty() => dao.isEmpty();

  Future<int> insert(TagsCompanion item) => dao.createEntry(item);

  Future<Tag> read(int id) => dao.readEntry(id);

  Future<bool> update(Insertable<Tag> item, { int timestamp }) => dao.updateEntry(item);

  Future<int> delete(int id) => dao.deleteEntry(id);

  Future<List<Tag>> Function(int) get list => dao.getTags;

  Future<List<Tag>> listWithSize(int deckId) => dao.getTagsWithSize(deckId);

  Future<List<String>> Function(int) get tagsOfVerse => dao.getTagsOfVerse;

  Future<void> Function(List<int>, int) get attachTag => dao.attachTag;

  Future<void> Function(List<int>, int) get removeTag => dao.removeTag;

  Future<bool> Function(List<int>, int) get eachHasTag => dao.eachHasTag;

  Future<List<int>> Function(List<int>) get selectedTags => dao.selectedTags;
}

