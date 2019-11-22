import 'package:remem_me/dao/verse_dao.dart';
import 'package:remem_me/model/entity.dart';
import 'package:remem_me/model/label.dart';
import 'package:sqflite/sqflite.dart';

import 'collection_dao.dart';
import 'dao.dart';

class LabelDao extends Dao<Label> {
  LabelDao() : super(TABLE);
  static const TABLE = 'label';
  static const JOIN_TABLE = 'verse_label';
  static const CREATE_TABLE = "CREATE TABLE IF NOT EXISTS ${LabelDao.TABLE} ("
      "${Entity.COLUMNS}"
      "text TEXT NOT NULL, "
      "collection_id INTEGER NOT NULL, "
      "FOREIGN KEY (collection_id) REFERENCES ${CollectionDao.TABLE} (id)"
      ");";
  static const CREATE_JOIN_TABLE = "CREATE TABLE IF NOT EXISTS ${LabelDao.JOIN_TABLE} ("
      "verse_id INTEGER NOT NULL, "
      "label_id INTEGER NOT NULL, "
      "FOREIGN KEY (verse_id) REFERENCES ${VerseDao.TABLE} (id), "
      "FOREIGN KEY (label_id) REFERENCES ${LabelDao.TABLE} (id), "
      "PRIMARY KEY (verse_id, label_id)"
      ") WITHOUT ROWID;";

  Label fromDatabaseJson(Map<String, dynamic> data) =>
      Label.fromDatabaseJson(data);

  /// Get all labels of a collection
  Future<List<Label>> getLabels(int collectionId) async {
    final db = await dbProvider.database;

    List<Map<String, dynamic>> result;

    result = await db
        .query(TABLE, where: 'collection_id = ?', whereArgs: [collectionId]);

    return result.isEmpty
        ? []
        : result.map((item) => Label.fromDatabaseJson(item)).toList();
  }

  /// Get all labels of a collection with their sizes
  Future<List<Label>> getLabelsWithSize(int collectionId) async {
    final db = await dbProvider.database;

    List<Map<String, dynamic>> result;

    result = await db.query(
      '${LabelDao.TABLE} LEFT JOIN (${LabelDao.JOIN_TABLE} INNER JOIN ${VerseDao.TABLE} ON verse_id = ${VerseDao.TABLE}.id) ON ${LabelDao.TABLE}.id = label_id',
      distinct: true,
      columns: [
        '${LabelDao.TABLE}.id',
        '${LabelDao.TABLE}.timestamp',
        '${LabelDao.TABLE}.text',
//          'count(verse_id) size',
      ],
        where: '${LabelDao.TABLE}.collection_id = ?',
        whereArgs: [collectionId],
//        groupBy: 'label_id'
    );

    return result.isEmpty
        ? []
        : result.map((item) => Label.fromDatabaseJson(item)).toList();
  }

  Future<List<String>> getLabelsOfVerse(int verseId) async {
    final db = await dbProvider.database;
    final result = await db.query(
        '$TABLE INNER JOIN $JOIN_TABLE ON label_id = id',
        columns: ['text'],
        where: 'verse_id = ?',
        whereArgs: [verseId]);
    return result.isEmpty
        ? []
        : result.map((item) => item['text'] as String).toList();
  }

  Future<bool> eachHasLabel(List<int> verseIds, int labelId) async {
    final db = await dbProvider.database;
    final result = await db.query(JOIN_TABLE,
        columns: ['COUNT(*) as size'],
        where: 'verse_id IN ? AND label_id = ? ',
        whereArgs: [verseIds, labelId]);
    return verseIds.length == result[0]['size'];
  }

  Future<List<int>> selectedLabels(List<int> verseIds) async {
    final db = await dbProvider.database;
    final result = await db.rawQuery('SELECT label_id '
        'FROM (SELECT label_id, COUNT(verse_id) as size '
        'FROM $JOIN_TABLE WHERE verse_id IN (${verseIds.join(', ')}) '
        'GROUP BY label_id) '
        'WHERE SIZE = ${verseIds.length}');
    final selectedLabels =
        result.map((item) => item['label_id'] as int).toList();
    return selectedLabels;
  }

  Future<void> attachLabel(List<int> verseIds, int labelId) async {
    final db = await dbProvider.database;
    verseIds.forEach((verseId) async {
      await db.insert(
          LabelDao.JOIN_TABLE, {"verse_id": verseId, "label_id": labelId},
          conflictAlgorithm: ConflictAlgorithm.ignore);
    });
  }

  Future<void> removeLabel(List<int> verseIds, int labelId) async {
    final db = await dbProvider.database;
    verseIds.forEach((verseId) async {
      await db.delete(LabelDao.JOIN_TABLE,
          where: 'verse_id = ? AND label_id = ?',
          whereArgs: [verseId, labelId]);
    });
  }
}
