// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verses_dao.dart';

// **************************************************************************
// DaoGenerator
// **************************************************************************

mixin _$VersesDaoMixin on DatabaseAccessor<UserDatabase> {
  $VersesTable get verses => db.verses;
  CountByDeckResult _rowToCountByDeckResult(QueryRow row) {
    return CountByDeckResult(
      deckId: row.readString('deck_id'),
      deckSize: row.readInt('deck_size'),
    );
  }

  Selectable<CountByDeckResult> _countByDeckQuery() {
    return customSelectQuery(
        'SELECT deck_id, COUNT(id) as deck_size FROM verses GROUP BY deck_id',
        variables: [],
        readsFrom: {verses}).map(_rowToCountByDeckResult);
  }

  Future<List<CountByDeckResult>> _countByDeck() {
    return _countByDeckQuery().get();
  }

  Stream<List<CountByDeckResult>> _watchCountByDeck() {
    return _countByDeckQuery().watch();
  }
}

class CountByDeckResult {
  final String deckId;
  final int deckSize;
  CountByDeckResult({
    this.deckId,
    this.deckSize,
  });
}
