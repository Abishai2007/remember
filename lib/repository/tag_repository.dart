import 'package:remem_me/dao/tag_dao.dart';
import 'package:remem_me/model/tag.dart';
import 'package:remem_me/repository/repository.dart';

/// Proxy bridge between different data sources
class TagRepository extends Repository<Tag> {
  TagRepository._constructor();
  static final TagRepository _instance = TagRepository._constructor();
  static TagRepository get instance => _instance;
  final TagDao dao = TagDao();

  Function(int) get list => dao.getTags;

  Future<List<Tag>> listWithSize(int deckId) => dao.getTagsWithSize(deckId);

  Function(int) get tagsOfVerse => dao.getTagsOfVerse;

  Function(List<int>, int) get attachTag => dao.attachTag;

  Function(List<int>, int) get removeTag => dao.removeTag;

  Function(List<int>, int) get eachHasTag => dao.eachHasTag;

  Function(List<int>) get selectedTags => dao.selectedTags;
}

