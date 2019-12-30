// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tag_dao.dart';

// **************************************************************************
// DaoGenerator
// **************************************************************************

mixin _$TagsDaoMixin on DatabaseAccessor<UserDatabase> {
  $TagsTable get tags => db.tags;
  $VerseTagRelationsTable get verseTagRelations => db.verseTagRelations;
  $VersesTable get verses => db.verses;
  TagsWithSizeResult _rowToTagsWithSizeResult(QueryRow row) {
    return TagsWithSizeResult(
      id: row.readInt('id'),
      name: row.readString('name'),
      modified: row.readDateTime('modified'),
      size: row.readInt('size'),
      deckId: row.readInt('deck_id'),
    );
  }

  Selectable<TagsWithSizeResult> _tagsWithSizeQuery(int var1) {
    return customSelectQuery(
        'SELECT id, name, modified, id as size, deck_id\n      FROM tags \n      WHERE deck_id = ?',
        variables: [Variable.withInt(var1)],
        readsFrom: {tags}).map(_rowToTagsWithSizeResult);
  }

  Future<List<TagsWithSizeResult>> _tagsWithSize(int var1) {
    return _tagsWithSizeQuery(var1).get();
  }

  Stream<List<TagsWithSizeResult>> _watchTagsWithSize(int var1) {
    return _tagsWithSizeQuery(var1).watch();
  }

  Selectable<int> _eachHasTagQuery(List<int> var1, int var2) {
    var $arrayStartIndex = 1;
    final expandedvar1 = $expandVar($arrayStartIndex, var1.length);
    $arrayStartIndex += var1.length;
    return customSelectQuery(
        'SELECT COUNT(*) as size FROM verse_tag_relations WHERE verse_id IN ($expandedvar1) AND tag_id = ?',
        variables: [
          for (var $ in var1) Variable.withInt($),
          Variable.withInt(var2)
        ],
        readsFrom: {
          verseTagRelations
        }).map((QueryRow row) => row.readInt('size'));
  }

  Future<List<int>> _eachHasTag(List<int> var1, int var2) {
    return _eachHasTagQuery(var1, var2).get();
  }

  Stream<List<int>> _watchEachHasTag(List<int> var1, int var2) {
    return _eachHasTagQuery(var1, var2).watch();
  }

  SelectedTagsResult _rowToSelectedTagsResult(QueryRow row) {
    return SelectedTagsResult(
      tagId: row.readInt('tag_id'),
      size: row.readInt('size'),
    );
  }

  Selectable<SelectedTagsResult> _selectedTagsQuery(List<int> var1) {
    var $arrayStartIndex = 1;
    final expandedvar1 = $expandVar($arrayStartIndex, var1.length);
    $arrayStartIndex += var1.length;
    return customSelectQuery(
        'SELECT tag_id, COUNT(*) as size \n       FROM verse_tag_relations WHERE verse_id IN ($expandedvar1) \n       GROUP BY tag_id',
        variables: [for (var $ in var1) Variable.withInt($)],
        readsFrom: {verseTagRelations}).map(_rowToSelectedTagsResult);
  }

  Future<List<SelectedTagsResult>> _selectedTags(List<int> var1) {
    return _selectedTagsQuery(var1).get();
  }

  Stream<List<SelectedTagsResult>> _watchSelectedTags(List<int> var1) {
    return _selectedTagsQuery(var1).watch();
  }
}

class TagsWithSizeResult {
  final int id;
  final String name;
  final DateTime modified;
  final int size;
  final int deckId;
  TagsWithSizeResult({
    this.id,
    this.name,
    this.modified,
    this.size,
    this.deckId,
  });
}

class SelectedTagsResult {
  final int tagId;
  final int size;
  SelectedTagsResult({
    this.tagId,
    this.size,
  });
}
