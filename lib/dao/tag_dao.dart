import 'package:moor/moor.dart';
import 'package:remem_me/dao/verse_dao.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/util/date.dart';
import 'package:remem_me/util/id.dart';

part 'tag_dao.g.dart';

class Tags extends Table {
  IntColumn get id => integer()();

  IntColumn get modified => integer()();

  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  TextColumn get name => text()();

  IntColumn get deckId => integer().customConstraint('REFERENCES decks(id)')();

  @override
  Set<Column> get primaryKey => {id};
}

class VerseTagRelations extends Table {
  IntColumn get verseId =>
      integer().customConstraint('REFERENCES verses(id)')();

  IntColumn get tagId => integer().customConstraint('REFERENCES tags(id)')();

  @override
  Set<Column> get primaryKey => {verseId, tagId};

  @override
  bool get withoutRowId => true;
}

@UseDao(tables: [
  Tags,
  VerseTagRelations,
  Verses
], queries: {
  '_tagsWithSize': '''
      SELECT id, name, modified, id as size, deck_id
      FROM tags 
      WHERE deck_id = ?
      ''',
  '_eachHasTag': '''
      SELECT COUNT(*) as size FROM verse_tag_relations WHERE verse_id IN ? AND tag_id = ? 
      ''',
  '_selectedTags': '''
       SELECT tag_id, COUNT(*) as size 
       FROM verse_tag_relations WHERE verse_id IN ? 
       GROUP BY tag_id
      '''
})
class TagsDao extends DatabaseAccessor<UserDatabase> with _$TagsDaoMixin {
  TagsDao(UserDatabase db) : super(db);

  /// Gets all items
  Future<List<Tag>> all() => select(tags).get();

  /// Tests if table is empty
  Future<bool> isEmpty() async {
    var result = await (select(tags)..limit(1)).get();
    return result.isEmpty;
  }

  /// Adds new record
  Future<int> createEntry(TagsCompanion entry) async {
    int id = IdUtil.generate();
    await into(tags).insert(entry.copyWith(id: Value(id), modified: Value(DateUtil.now())));
    return id;
  }

  /// Reads existing record
  Future<Tag> readEntry(int id) {
    return (select(tags)..where((tag) => tag.id.equals(id))).getSingle();
  }

  /// Updates  record
  Future<bool> updateEntry(Insertable<Tag> entry) {
    final TagsCompanion companion = entry.createCompanion(false);
    assert(companion.id.present);
    return update(tags).replace(companion.copyWith(modified: Value(DateUtil.now())));
  }

  /// Deletes record
  Future deleteEntry(int id) {
    return (delete(tags)..where((tag) => tag.id.equals(id))).go();
  }

  /// Get all tags of a deck
  Future<List<Tag>> getTags(int deckId) {
    return (select(tags)..where((verse) => verse.deckId.equals(deckId))).get();
  }

  /// Get all tags of a deck with their sizes
  Future<List<Tag>> getTagsWithSize(int deckId) async {
    final List<TagsWithSizeResult> tagsWithSize = await _tagsWithSize(deckId);
    final List<Tag> tags = <Tag>[];
    tagsWithSize.forEach((tagWithSize) => tags.add(Tag(
        id: tagWithSize.id,
        deckId: tagWithSize.deckId,
        modified: tagWithSize.modified,
        name: tagWithSize.name,
        deleted: false)));
    return tags;
  }

  Future<List<String>> getTagsOfVerse(int verseId) async {
    final result = await (select(tags).join([
      innerJoin(verseTagRelations, tags.id.equalsExp(verseTagRelations.tagId)),
      innerJoin(verses, verses.id.equalsExp(verseTagRelations.verseId))
    ])
          ..where(verses.id.equals(verseId)))
        .get();
    return result.map((row) {
      return row.readTable(tags).name;
    }).toList();
  }

  Future<bool> eachHasTag(List<int> verseIds, int tagId) async {
    final result = await _eachHasTag(verseIds, tagId);
    return verseIds.length == result[0];
  }

  Future<List<int>> selectedTags(List<int> verseIds) async {
    final result = await _selectedTags(verseIds);
    return result
        .where((row) => row.size == verseIds.length)
        .map((row) => row.tagId).toList();
  }

  Future<void> attachTag(List<int> verseIds, int tagId) async {
    verseIds.forEach((verseId) async {
      await into(verseTagRelations).insert(
          VerseTagRelation(verseId: verseId, tagId: tagId),
          mode: InsertMode.insertOrIgnore);
    });
  }

  Future<void> removeTag(List<int> verseIds, int tagId) async {
    verseIds.forEach((verseId) async {
      await (delete(verseTagRelations)
            ..where((entry) =>
                entry.verseId.equals(verseId) & entry.tagId.equals(tagId)))
          .go();
    });
  }
}
