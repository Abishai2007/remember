import 'package:remem_me/model/collection.dart';
import 'package:remem_me/model/entity.dart';

import 'dao.dart';

class CollectionDao extends Dao<Collection> {
  CollectionDao() : super(TABLE);
  static const TABLE = 'collection';
  static const CREATE_TABLE = "CREATE TABLE IF NOT EXISTS ${CollectionDao.TABLE} ("
      "${Entity.COLUMNS}"
      "title TEXT NOT NULL, "
      "language_ref TEXT NOT NULL, "
      "language_psg TEXT NOT NULL, "
      "label TEXT, "
      "description TEXT, "
      "website TEXT, "
      "is_public INTEGER NOT NULL"
      ");";

  Collection fromDatabaseJson(Map<String, dynamic> data) => Collection.fromDatabaseJson(data);

}
