// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tags_dao.dart';

// **************************************************************************
// DaoGenerator
// **************************************************************************

mixin _$TagsDaoMixin on DatabaseAccessor<UserDatabase> {
  $TagsTable get tags => attachedDatabase.tags;
  $VerseTagRelationsTable get verseTagRelations =>
      attachedDatabase.verseTagRelations;
  $VersesTable get verses => attachedDatabase.verses;
  Selectable<TagsWithSizeResult> _tagsWithSize(String var1) {
    return customSelect(
        'SELECT id, name, modified, id as size, deck_id\n      FROM tags \n      WHERE deck_id = ?',
        variables: [Variable.withString(var1)],
        readsFrom: {tags}).map((QueryRow row) {
      return TagsWithSizeResult(
        id: row.readString('id'),
        name: row.readString('name'),
        modified: row.readInt('modified'),
        size: row.readString('size'),
        deckId: row.readString('deck_id'),
      );
    });
  }

  Selectable<int> _eachHasTag(List<String> var1, String var2) {
    var $arrayStartIndex = 1;
    final expandedvar1 = $expandVar($arrayStartIndex, var1.length);
    $arrayStartIndex += var1.length;
    return customSelect(
        'SELECT COUNT(*) as size FROM verse_tag_relations WHERE verse_id IN ($expandedvar1) AND tag_id = ?',
        variables: [
          for (var $ in var1) Variable.withString($),
          Variable.withString(var2)
        ],
        readsFrom: {
          verseTagRelations
        }).map((QueryRow row) => row.readInt('size'));
  }

  Selectable<SelectedTagsResult> _selectedTags(List<String> var1) {
    var $arrayStartIndex = 1;
    final expandedvar1 = $expandVar($arrayStartIndex, var1.length);
    $arrayStartIndex += var1.length;
    return customSelect(
        'SELECT tag_id, COUNT(*) as size \n       FROM verse_tag_relations WHERE verse_id IN ($expandedvar1) \n       GROUP BY tag_id',
        variables: [for (var $ in var1) Variable.withString($)],
        readsFrom: {verseTagRelations}).map((QueryRow row) {
      return SelectedTagsResult(
        tagId: row.readString('tag_id'),
        size: row.readInt('size'),
      );
    });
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
