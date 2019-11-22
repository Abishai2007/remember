import 'package:remem_me/dao/verse_dao.dart';
import 'package:remem_me/model/entity.dart';
import 'package:remem_me/model/tag.dart';
import 'package:sqflite/sqflite.dart';

import 'deck_dao.dart';
import 'dao.dart';

class TagDao extends Dao<Tag> {
  TagDao() : super(TABLE);
  static const TABLE = 'tag';
  static const JOIN_TABLE = 'verse_tag';
  static const CREATE_TABLE = "CREATE TABLE IF NOT EXISTS ${TagDao.TABLE} ("
      "${Entity.COLUMNS}"
      "text TEXT NOT NULL, "
      "deck_id INTEGER NOT NULL, "
      "FOREIGN KEY (deck_id) REFERENCES ${DeckDao.TABLE} (id)"
      ");";
  static const CREATE_JOIN_TABLE = "CREATE TABLE IF NOT EXISTS ${TagDao.JOIN_TABLE} ("
      "verse_id INTEGER NOT NULL, "
      "tag_id INTEGER NOT NULL, "
      "FOREIGN KEY (verse_id) REFERENCES ${VerseDao.TABLE} (id), "
      "FOREIGN KEY (tag_id) REFERENCES ${TagDao.TABLE} (id), "
      "PRIMARY KEY (verse_id, tag_id)"
      ") WITHOUT ROWID;";

  Tag fromDatabaseJson(Map<String, dynamic> data) =>
      Tag.fromDatabaseJson(data);

  /// Get all tags of a deck
  Future<List<Tag>> getTags(int deckId) async {
    final db = await dbProvider.database;

    List<Map<String, dynamic>> result;

    result = await db
        .query(TABLE, where: 'deck_id = ?', whereArgs: [deckId]);

    return result.isEmpty
        ? []
        : result.map((item) => Tag.fromDatabaseJson(item)).toList();
  }

  /// Get all tags of a deck with their sizes
  Future<List<Tag>> getTagsWithSize(int deckId) async {
    final db = await dbProvider.database;

    List<Map<String, dynamic>> result;

    result = await db.query(
      '${TagDao.TABLE} LEFT JOIN (${TagDao.JOIN_TABLE} INNER JOIN ${VerseDao.TABLE} ON verse_id = ${VerseDao.TABLE}.id) ON ${TagDao.TABLE}.id = tag_id',
      distinct: true,
      columns: [
        '${TagDao.TABLE}.id',
        '${TagDao.TABLE}.timestamp',
        '${TagDao.TABLE}.text',
//          'count(verse_id) size',
      ],
        where: '${TagDao.TABLE}.deck_id = ?',
        whereArgs: [deckId],
//        groupBy: 'tag_id'
    );

    return result.isEmpty
        ? []
        : result.map((item) => Tag.fromDatabaseJson(item)).toList();
  }

  Future<List<String>> getTagsOfVerse(int verseId) async {
    final db = await dbProvider.database;
    final result = await db.query(
        '$TABLE INNER JOIN $JOIN_TABLE ON tag_id = id',
        columns: ['text'],
        where: 'verse_id = ?',
        whereArgs: [verseId]);
    return result.isEmpty
        ? []
        : result.map((item) => item['text'] as String).toList();
  }

  Future<bool> eachHasTag(List<int> verseIds, int tagId) async {
    final db = await dbProvider.database;
    final result = await db.query(JOIN_TABLE,
        columns: ['COUNT(*) as size'],
        where: 'verse_id IN ? AND tag_id = ? ',
        whereArgs: [verseIds, tagId]);
    return verseIds.length == result[0]['size'];
  }

  Future<List<int>> selectedTags(List<int> verseIds) async {
    final db = await dbProvider.database;
    final result = await db.rawQuery('SELECT tag_id '
        'FROM (SELECT tag_id, COUNT(verse_id) as size '
        'FROM $JOIN_TABLE WHERE verse_id IN (${verseIds.join(', ')}) '
        'GROUP BY tag_id) '
        'WHERE SIZE = ${verseIds.length}');
    final selectedTags =
        result.map((item) => item['tag_id'] as int).toList();
    return selectedTags;
  }

  Future<void> attachTag(List<int> verseIds, int tagId) async {
    final db = await dbProvider.database;
    verseIds.forEach((verseId) async {
      await db.insert(
          TagDao.JOIN_TABLE, {"verse_id": verseId, "tag_id": tagId},
          conflictAlgorithm: ConflictAlgorithm.ignore);
    });
  }

  Future<void> removeTag(List<int> verseIds, int tagId) async {
    final db = await dbProvider.database;
    verseIds.forEach((verseId) async {
      await db.delete(TagDao.JOIN_TABLE,
          where: 'verse_id = ? AND tag_id = ?',
          whereArgs: [verseId, tagId]);
    });
  }
}
