import 'dart:collection';

import 'package:app_core/app_core.dart';
import 'package:repository/repository.dart';

import '../blocs.dart';

class TagsBloc extends EntitiesBloc<TagEntity> {

  TagsBloc()
      : super(
            repository: di.get<EntitiesRepository<TagEntity>>(),
            initialState: InitialEntitiesState<TagEntity>()) {
    subscribeToAccountChange();
  }

  @override
  List<TagEntity> sorted(Iterable<TagEntity> entities) {
    return SplayTreeSet<TagEntity>.of(
        entities, (a, b) => a.text.compareTo(b.text)).toList();
  }
}
