import 'package:remem_me/dao/verse_dao.dart';
import 'package:remem_me/model/label.dart';
import 'package:sqflite/sqflite.dart';

import 'dao.dart';

class LabelDao extends Dao<Label> {
  static const TABLE = 'label';
  static const JOIN_TABLE = 'verse_label';

  LabelDao() : super(TABLE);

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
        '${LabelDao.TABLE} LEFT JOIN ${LabelDao.JOIN_TABLE} '
        'ON ${LabelDao.TABLE}.id = label_id '
        'INNER JOIN ${VerseDao.TABLE} '
        'ON verse_id = ${VerseDao.TABLE}.id',
        columns: [
          '${LabelDao.TABLE}.id',
          '${LabelDao.TABLE}.timestamp',
          '${LabelDao.TABLE}.name',
          'count(verse_id) size',
        ],
        where: '${LabelDao.TABLE}.collection_id = ?',
        whereArgs: [collectionId],
        groupBy: 'label_id');

    return result.isEmpty
        ? []
        : result.map((item) => Label.fromDatabaseJson(item)).toList();
  }

  Future<bool> haveLabel(List<int> verseIds, int labelId) async {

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
      await db.delete(
          LabelDao.JOIN_TABLE, where: 'verse_id = ? AND label_id = ?', whereArgs: [verseId, labelId]);
    });
  }

}
