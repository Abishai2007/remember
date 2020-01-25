import 'package:moor/moor.dart';
import 'package:remem_me/dao/entities_dao.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/model/tags.dart';
import 'package:remem_me/model/verses.dart';
import 'package:remem_me/util/date.dart';
import 'package:remem_me/util/id.dart';

part 'tags_dao.g.dart';


@UseDao(tables: [
  Tags,
  VerseTagRelations,
  Verses
], queries: {
  '_tagsWithSize': '''
      SELECT id, name, modified, id as size, deck_id
      FROM tags 
      WHERE deck_id = ?
      ''',
  '_eachHasTag': '''
      SELECT COUNT(*) as size FROM verse_tag_relations WHERE verse_id IN ? AND tag_id = ? 
      ''',
  '_selectedTags': '''
       SELECT tag_id, COUNT(*) as size 
       FROM verse_tag_relations WHERE verse_id IN ? 
       GROUP BY tag_id
      '''
})
class TagsDao extends EntitiesDao<Tags, Tag> with _$TagsDaoMixin {
  TagsDao(UserDatabase db) : super(db, db.tags);


  /// Get all tags of a deck
  Future<List<Tag>> getTags(String deckId) {
    return (select(tags)..where((verse) => verse.deckId.equals(deckId))).get();
  }

  /// Get all tags of a deck with their sizes
  Future<List<Tag>> getTagsWithSize(String deckId) async {
    final List<TagsWithSizeResult> tagsWithSize = await _tagsWithSize(deckId);
    final List<Tag> tags = <Tag>[];
    tagsWithSize.forEach((tagWithSize) => tags.add(Tag(
        id: tagWithSize.id,
        deckId: tagWithSize.deckId,
        modified: tagWithSize.modified,
        name: tagWithSize.name,
        deleted: false)));
    return tags;
  }

  Future<List<String>> getTagsOfVerse(String verseId) async {
    final result = await (select(tags).join([
      innerJoin(verseTagRelations, tags.id.equalsExp(verseTagRelations.tagId)),
      innerJoin(verses, verses.id.equalsExp(verseTagRelations.verseId))
    ])
          ..where(verses.id.equals(verseId)))
        .get();
    return result.map((row) {
      return row.readTable(tags).name;
    }).toList();
  }

  Future<bool> eachHasTag(List<String> verseIds, String tagId) async {
    final result = await _eachHasTag(verseIds, tagId);
    return verseIds.length == result[0];
  }

  Future<List<String>> selectedTags(List<String> verseIds) async {
    final result = await _selectedTags(verseIds);
    return result
        .where((row) => row.size == verseIds.length)
        .map((row) => row.tagId)
        .toList();
  }

  Future<void> attachTags(List<String> verseIds, List<String> tagIds) async {
    verseIds.forEach((verseId) {
      tagIds.forEach((tagId) async {
        await into(verseTagRelations).insert(
            VerseTagRelation(verseId: verseId, tagId: tagId),
            mode: InsertMode.insertOrIgnore);
      });
    });
  }

  Future<void> removeTag(List<String> verseIds, String tagId) async {
    verseIds.forEach((verseId) async {
      await (delete(verseTagRelations)
            ..where((entry) =>
                entry.verseId.equals(verseId) & entry.tagId.equals(tagId)))
          .go();
    });
  }

  Future<void> clearTags(List<String> verseIds) async {
    verseIds.forEach((verseId) async {
      await (delete(verseTagRelations)
        ..where((entry) =>
        entry.verseId.equals(verseId)))
          .go();
    });
  }
}
