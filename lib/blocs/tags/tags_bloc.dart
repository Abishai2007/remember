import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:collection/src/iterable_extensions.dart';
import 'package:repository/repository.dart';

import '../blocs.dart';

class TagsBloc extends EntitiesBloc<TagEntity, TagsRepository> {
  late CurrentAccount currentAccount;
  late StreamSubscription accountsSubscription;

  TagsBloc({
    required TagsRepository tagsRepository,
  }) : super(
            repository: tagsRepository,
            initialState: InitialEntitiesState<TagEntity>()) {
    currentAccount = inject<CurrentAccount>();
    accountsSubscription = currentAccount.stream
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
