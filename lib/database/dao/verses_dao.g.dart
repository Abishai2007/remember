// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verses_dao.dart';

// **************************************************************************
// DaoGenerator
// **************************************************************************

mixin _$VersesDaoMixin on DatabaseAccessor<UserDatabase> {
  $VersesTable get verses => attachedDatabase.verses;
  Selectable<CountByDeckResult> _countByDeck() {
    return customSelect(
        'SELECT deck_id, COUNT(id) as deck_size FROM verses GROUP BY deck_id',
        variables: [],
        readsFrom: {verses}).map((QueryRow row) {
      return CountByDeckResult(
        deckId: row.readString('deck_id'),
        deckSize: row.readInt('deck_size'),
      );
    });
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
