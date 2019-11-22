import 'package:remem_me/model/deck.dart';
import 'package:remem_me/model/entity.dart';

import 'dao.dart';

class DeckDao extends Dao<Deck> {
  DeckDao() : super(TABLE);
  static const TABLE = 'deck';
  static const CREATE_TABLE = "CREATE TABLE IF NOT EXISTS ${DeckDao.TABLE} ("
      "${Entity.COLUMNS}"
      "title TEXT NOT NULL, "
      "language_ref TEXT NOT NULL, "
      "language_psg TEXT NOT NULL, "
      "label TEXT, "
      "description TEXT, "
      "website TEXT, "
      "published INTEGER NOT NULL"
      ");";

  Deck fromDatabaseJson(Map<String, dynamic> data) => Deck.fromDatabaseJson(data);

}
