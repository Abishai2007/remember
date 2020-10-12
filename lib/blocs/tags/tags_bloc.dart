import 'dart:async';

import 'package:meta/meta.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/blocs/tags/tags.dart';
import 'package:repository_core/repository_core.dart';

class TagsBloc extends EntitiesBloc<Tag, TagsRepository> {
  final TagsRepository tagsRepository;

  TagsBloc({
    @required this.tagsRepository,
  }) : super(
            repository: tagsRepository, initialState: EntitiesLoadInProgress<Tag>());

  @override
  Stream<EntitiesState<Tag>> mapEventToState(EntitiesEvent<Tag> event) async* {
    yield* super.mapEventToState(event);
    if (event is TagCustomized) {
      // yield* _mapTagCustomizedToState();
    }
  }
}
