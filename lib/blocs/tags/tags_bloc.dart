import 'package:app_core/app_core.dart';
import 'package:collection/collection.dart';
import 'package:repository/repository.dart';

import '../blocs.dart';

class TagsBloc extends EntitiesBloc<TagEntity, TagEntity> {
  TagsBloc()
      : super(
            repository: di.get<EntitiesRepository<TagEntity>>(),
            initialState: const InitialEntitiesState<TagEntity>()) {
    subscribeToAccountChange();
  }

  @override
  List<TagEntity> toSorted(Iterable<TagEntity> items) {
    return items.toSet().sortedBy((it) => it.text);
  }

  @override
  Future<Iterable<TagEntity>> toModels(Iterable<TagEntity> entities) {
    return Future.value(entities);
  }
}
