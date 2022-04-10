import 'dart:async';

import 'package:collection/src/iterable_extensions.dart';
import 'package:repository/repository.dart';

import '../blocs.dart';

class TagsBloc extends EntitiesBloc<TagEntity, TagsRepository> {
  final AccountsBloc accountsBloc;
  late StreamSubscription accountsSubscription;

  TagsBloc({
    required TagsRepository tagsRepository,
    required this.accountsBloc,
  }) : super(
            repository: tagsRepository,
            initialState: InitialEntitiesState<TagEntity>()) {
    accountsSubscription = accountsBloc.currentAccountStream
        .listen(onCurrentAccountChange);
    // listen() does not replay earlier events -> update with current state
    // todo: onCurrentAccountChange(accountsBloc.state);
  }

  @override
  Future<void> close() {
    accountsSubscription.cancel();
    return super.close();
  }

  @override
  List<TagEntity> sort(List<TagEntity> entities) {
    return entities.sortedBy((entity) => entity.text);
  }
}
