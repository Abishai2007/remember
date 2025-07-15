import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:repository/repository.dart';

import '../../util/verse_util.dart';
import '../blocs.dart';

class TagsBloc extends EntitiesBloc<TagEntity, TagEntity> {
  TagsBloc()
      : super(initialState: const InitialEntitiesState<TagEntity>()) {
    subscribeToAccountSelected();
  }

  @override
  EntitiesRepository<TagEntity> get repository =>
      I<EntitiesRepository<TagEntity>>();

  @override
  Future<List<TagEntity>> toSorted(Iterable<TagEntity> items) async {
    int compareTagEntities(TagEntity a, TagEntity b) =>
        VerseUtil.compareInitialNumbers(a.text, b.text);
    return compute(ListUtil.sort<TagEntity>,
        (items: items, compare: compareTagEntities));
  }

  @override
  Future<List<TagEntity>> toModels(Iterable<TagEntity> entities) async {
    return entities.toList();
  }
}
