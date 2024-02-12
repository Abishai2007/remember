import 'package:app_core/app_core.dart';
import 'package:collection/collection.dart';
import 'package:repository/repository.dart';

import '../blocs.dart';

class TagsBloc extends EntitiesBloc<TagEntity, TagEntity> {
  TagsBloc()
      : super(
            repository: di<EntitiesRepository<TagEntity>>(),
            initialState: const InitialEntitiesState<TagEntity>()) {
    subscribeToAccountSelected();
  }

  @override
  Future<List<TagEntity>> toSorted(Iterable<TagEntity> items) async {
    return items.toSet().sortedBy((it) => it.text);
  }

  @override
  Future<List<TagEntity>> toModels(Iterable<TagEntity> entities) async {
    return entities.toList();
  }
}
