import 'package:moor_flutter/moor_flutter.dart';
import 'package:remem_me/dao/verse_dao.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/model/entity.dart';
import 'package:sqflite/sqflite.dart';

import 'dao.dart';

part 'tag_dao.g.dart';

class Tags extends Entities {
  TextColumn get name => text()();

  IntColumn get deckId => integer().customConstraint('REFERENCES decks(id)')();
}

class VerseTagRelations extends Table {
  IntColumn get verseId =>
      integer().customConstraint('REFERENCES verses(id)')();

  IntColumn get tagId => integer().customConstraint('REFERENCES tags(id)')();

  @override
  Set<Column> get primaryKey => {verseId, tagId};
}

@UseDao(tables: [
  Tags,
  VerseTagRelations,
  Verses
], queries: {
  '_getTagsWithSize': '''
      SELECT id, name, timestamp, id as size
      FROM tags 
      WHERE deck_id = ?
      ''',
  '_eachHasTag': '''
      SELECT COUNT(*) as size FROM verse_tag_relations WHERE verse_id IN ? AND tag_id = ? 
      ''',
  '_selectedTags': '''
      SELECT tag_id FROM 
        (SELECT tag_id as tag_id, COUNT(verse_id) as size 
        FROM verse_tag_relations WHERE verse_id IN ? 
        GROUP BY tag_id)
        WHERE size = ?
      '''
})
class TagsDao extends DatabaseAccessor<UserDatabase> with _$TagsDaoMixin {
  TagsDao(UserDatabase db) : super(db);

  /// Gets all items
  Future<List<Tag>> get all => select(tags).get();

  /// Tests if table is empty
  Future<bool> isEmpty() async {
    var result = await (select(tags)..limit(1)).get();
    return result.isEmpty;
  }

  /// Adds new record
  Future<int> create(TagsCompanion entry) {
    return into(tags).insert(entry);
  }

  /// Reads existing record
  Future<Tag> read(int id) {
    return (select(tags)..where((tag) => tag.id.equals(id))).getSingle();
  }

  /// Updates  record
  Future<bool> updateEntry(TagsCompanion entry) {
    return update(tags).replace(entry);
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
    final result = await _getTagsWithSize(deckId);
    return result.map((row) => row as Tag);
  }

  Future<List<String>> getTagsOfVerse(int verseId) async {
    final result = await (select(tags).join([
      innerJoin(verseTagRelations, tags.id.equalsExp(verseTagRelations.tagId)),
      innerJoin(verses, verses.id.equalsExp(verseTagRelations.verseId))
    ])..where(verses.id.equals(verseId))).get();
    return result.map((row) => row as String);
  }

  Future<bool> eachHasTag(List<int> verseIds, int tagId) async {
    final result = await _eachHasTag(verseIds, tagId);
    return verseIds.length == result[0];
  }

  Future<List<int>> selectedTags(List<int> verseIds) {
    return _selectedTags(verseIds, verseIds.length);
  }

  Future<void> attachTag(List<int> verseIds, int tagId) async {
    verseIds.forEach((verseId) async {
      await into(verseTagRelations).insert(VerseTagRelation(verseId: verseId, tagId: tagId), mode: InsertMode.insertOrIgnore);
    });
  }

  Future<void> removeTag(List<int> verseIds, int tagId) async {
    verseIds.forEach((verseId) async {
      await (delete(verseTagRelations)
        ..where((entry) => entry.verseId.equals(verseId))
        ..where((entry) =>  entry.tagId.equals(tagId))).go();
    });
  }

}


