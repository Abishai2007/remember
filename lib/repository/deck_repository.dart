import 'package:remem_me/dao/deck_dao.dart';
import 'package:remem_me/model/deck.dart';
import 'package:remem_me/repository/repository.dart';

/// Proxy bridge between different data sources
class DeckRepository extends Repository<Deck> {
  DeckRepository._constructor();
  static final DeckRepository _instance = DeckRepository._constructor();
  static DeckRepository get instance => _instance;
  final DeckDao dao = DeckDao();
}
