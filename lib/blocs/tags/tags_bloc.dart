import 'package:app_core/app_core.dart';
import 'package:collection/src/iterable_extensions.dart';
import 'package:repository/repository.dart';

import '../blocs.dart';

class TagsBloc extends EntitiesBloc<TagEntity> {

  TagsBloc()
      : super(
            repository: inject.get<EntitiesRepository<TagEntity>>(),
            initialState: InitialEntitiesState<TagEntity>()) {
    subscribeToCurrentAccountChange();
  }

  @override
  List<TagEntity> sort(List<TagEntity> entities) {
    return entities.sortedBy((entity) => entity.text);
  }
}
