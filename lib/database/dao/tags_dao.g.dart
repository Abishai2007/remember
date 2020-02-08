// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tags_dao.dart';

// **************************************************************************
// DaoGenerator
// **************************************************************************

mixin _$TagsDaoMixin on DatabaseAccessor<UserDatabase> {
  $TagsTable get tags => db.tags;
  $VerseTagRelationsTable get verseTagRelations => db.verseTagRelations;
  $VersesTable get verses => db.verses;
  TagsWithSizeResult _rowToTagsWithSizeResult(QueryRow row) {
    return TagsWithSizeResult(
      id: row.readString('id'),
      name: row.readString('name'),
      modified: row.readInt('modified'),
      size: row.readString('size'),
      deckId: row.readString('deck_id'),
    );
  }

  Selectable<TagsWithSizeResult> _tagsWithSizeQuery(String var1) {
    return customSelectQuery(
        'SELECT id, name, modified, id as size, deck_id\n      FROM tags \n      WHERE deck_id = ?',
        variables: [Variable.withString(var1)],
        readsFrom: {tags}).map(_rowToTagsWithSizeResult);
  }

  Future<List<TagsWithSizeResult>> _tagsWithSize(String var1) {
    return _tagsWithSizeQuery(var1).get();
  }

  Stream<List<TagsWithSizeResult>> _watchTagsWithSize(String var1) {
    return _tagsWithSizeQuery(var1).watch();
  }

  Selectable<int> _eachHasTagQuery(List<String> var1, String var2) {
    var $arrayStartIndex = 1;
    final expandedvar1 = $expandVar($arrayStartIndex, var1.length);
    $arrayStartIndex += var1.length;
    return customSelectQuery(
        'SELECT COUNT(*) as size FROM verse_tag_relations WHERE verse_id IN ($expandedvar1) AND tag_id = ?',
        variables: [
          for (var $ in var1) Variable.withString($),
          Variable.withString(var2)
        ],
        readsFrom: {
          verseTagRelations
        }).map((QueryRow row) => row.readInt('size'));
  }

  Future<List<int>> _eachHasTag(List<String> var1, String var2) {
    return _eachHasTagQuery(var1, var2).get();
  }

  Stream<List<int>> _watchEachHasTag(List<String> var1, String var2) {
    return _eachHasTagQuery(var1, var2).watch();
  }

  SelectedTagsResult _rowToSelectedTagsResult(QueryRow row) {
    return SelectedTagsResult(
      tagId: row.readString('tag_id'),
      size: row.readInt('size'),
    );
  }

  Selectable<SelectedTagsResult> _selectedTagsQuery(List<String> var1) {
    var $arrayStartIndex = 1;
    final expandedvar1 = $expandVar($arrayStartIndex, var1.length);
    $arrayStartIndex += var1.length;
    return customSelectQuery(
        'SELECT tag_id, COUNT(*) as size \n       FROM verse_tag_relations WHERE verse_id IN ($expandedvar1) \n       GROUP BY tag_id',
        variables: [for (var $ in var1) Variable.withString($)],
        readsFrom: {verseTagRelations}).map(_rowToSelectedTagsResult);
  }

  Future<List<SelectedTagsResult>> _selectedTags(List<String> var1) {
    return _selectedTagsQuery(var1).get();
  }

  Stream<List<SelectedTagsResult>> _watchSelectedTags(List<String> var1) {
    return _selectedTagsQuery(var1).watch();
  }
}

class TagsWithSizeResult {
  final String id;
  final String name;
  final int modified;
  final String size;
  final String deckId;
  TagsWithSizeResult({
    this.id,
    this.name,
    this.modified,
    this.size,
    this.deckId,
  });
}

class SelectedTagsResult {
  final String tagId;
  final int size;
  SelectedTagsResult({
    this.tagId,
    this.size,
  });
}
