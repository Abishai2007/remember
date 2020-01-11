import 'package:moor/moor.dart';
import 'package:remem_me/dao/verse_dao.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/util/date.dart';
import 'package:remem_me/util/id.dart';

part 'tag_dao.g.dart';

class Tags extends Table {
  TextColumn get id => text()();

  IntColumn get modified => integer()();

  BoolColumn get modifiedLocally =>
      boolean().withDefault(const Constant(true))();

  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  TextColumn get name => text()();

  TextColumn get deckId => text().customConstraint('REFERENCES decks(id)')();

  @override
  Set<Column> get primaryKey => {id};
}

class VerseTagRelations extends Table {
  TextColumn get verseId => text().customConstraint('REFERENCES verses(id)')();

  TextColumn get tagId => text().customConstraint('REFERENCES tags(id)')();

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
      SELECT id, name, modified, modified_locally, id as size, deck_id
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
  Future<String> createEntry(TagsCompanion entry) async {
    String id = entry.id.present ? entry.id.value : IdUtil.generate();
    await into(tags)
        .insert(entry.copyWith(id: Value(id), modified: Value(DateUtil.now())));
    return id;
  }

  /// Reads existing record
  Future<Tag> readEntry(String id) {
    return (select(tags)..where((tag) => tag.id.equals(id))).getSingle();
  }

  /// Updates  record
  Future<bool> updateEntry(Insertable<Tag> entry) {
    final TagsCompanion companion = entry.createCompanion(false);
    assert(companion.id.present);
    return update(tags)
        .replace(companion.copyWith(modified: Value(DateUtil.now())));
  }

  /// Deletes record
  Future deleteEntry(String id) {
    return (delete(tags)..where((tag) => tag.id.equals(id))).go();
  }

  /// Get all tags of a deck
  Future<List<Tag>> getTags(String deckId) {
    return (select(tags)..where((verse) => verse.deckId.equals(deckId))).get();
  }

  /// Get all tags of a deck with their sizes
  Future<List<Tag>> getTagsWithSize(String deckId) async {
    final List<TagsWithSizeResult> tagsWithSize = await _tagsWithSize(deckId);
    final List<Tag> tags = <Tag>[];
    tagsWithSize.forEach((tagWithSize) => tags.add(Tag(
        id: tagWithSize.id,
        deckId: tagWithSize.deckId,
        modified: tagWithSize.modified,
        modifiedLocally: tagWithSize.modifiedLocally,
        name: tagWithSize.name,
        deleted: false)));
    return tags;
  }

  Future<List<String>> getTagsOfVerse(String verseId) async {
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

  Future<bool> eachHasTag(List<String> verseIds, String tagId) async {
    final result = await _eachHasTag(verseIds, tagId);
    return verseIds.length == result[0];
  }

  Future<List<String>> selectedTags(List<String> verseIds) async {
    final result = await _selectedTags(verseIds);
    return result
        .where((row) => row.size == verseIds.length)
        .map((row) => row.tagId)
        .toList();
  }

  Future<void> attachTags(List<String> verseIds, List<String> tagIds) async {
    verseIds.forEach((verseId) {
      tagIds.forEach((tagId) async {
        await into(verseTagRelations).insert(
            VerseTagRelation(verseId: verseId, tagId: tagId),
            mode: InsertMode.insertOrIgnore);
      });
    });
  }

  Future<void> removeTag(List<String> verseIds, String tagId) async {
    verseIds.forEach((verseId) async {
      await (delete(verseTagRelations)
            ..where((entry) =>
                entry.verseId.equals(verseId) & entry.tagId.equals(tagId)))
          .go();
    });
  }

  Future<void> clearTags(List<String> verseIds) async {
    verseIds.forEach((verseId) async {
      await (delete(verseTagRelations)
        ..where((entry) =>
        entry.verseId.equals(verseId)))
          .go();
    });
  }
}
