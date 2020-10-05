import 'package:moor/moor.dart';
import 'package:remem_me/database/dao/entities_dao.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/database/model/decks.dart';

part 'decks_dao.g.dart';

@UseDao(tables: [Decks])
class DecksDao extends EntitiesDao<Decks, Deck> with _$DecksDaoMixin {
  DecksDao(UserDatabase db) : super(db, db.decks);
}
