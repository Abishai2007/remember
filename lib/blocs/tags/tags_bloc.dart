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
    // Sorting is done on the main isolate because the number of tags is small
    // (expected to be < 100). This avoids the `NoSuchMethodError` (method not found: 'get$text')
    // that occurred when `TagEntity` objects were passed to a separate isolate
    // via `compute`. The issue was due to `TagEntity` methods not being properly
    // accessible in the new isolate after serialization.
    int compareTagEntities(TagEntity a, TagEntity b) =>
        VerseUtil.compareInitialNumbers(a.text, b.text);
    return items.toList()..sort(compareTagEntities);
  }

  @override
  Future<List<TagEntity>> toModels(Iterable<TagEntity> entities) async {
    return entities.toList();
  }
}
