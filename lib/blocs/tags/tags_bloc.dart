import 'dart:async';

import 'package:meta/meta.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/blocs/tags/tags.dart';
import 'package:repository_core/repository_core.dart';

class TagsBloc extends EntitiesBloc<TagEntity, TagsRepository> {

  TagsBloc({
    @required TagsRepository tagsRepository,
  }) : super(
            repository: tagsRepository, initialState: EntitiesLoadInProgress<TagEntity>());

  @override
  Stream<EntitiesState<TagEntity>> mapEventToState(EntitiesEvent<TagEntity> event) async* {
    yield* super.mapEventToState(event);
    if (event is TagCustomized) {
      // yield* _mapTagCustomizedToState();
    }
  }
}
