import 'package:remem_me/model/collection.dart';

import 'dao.dart';

class CollectionDao extends Dao<Collection> {
  static const TABLE = 'collection';

  CollectionDao() : super(TABLE);

  Collection fromDatabaseJson(Map<String, dynamic> data) => Collection.fromDatabaseJson(data);

}
