import 'package:remem_me/database/dao/decks_dao.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/repository/entity_repository.dart';

/// Proxy bridge between different data sources
class DeckRepository extends EntityRepository<DecksDao, Deck> {
  DeckRepository._constructor() : super(DecksDao(UserDatabase()));
  static final DeckRepository _instance = DeckRepository._constructor();
  static DeckRepository get instance => _instance;
}
