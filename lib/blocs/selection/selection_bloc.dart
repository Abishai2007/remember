import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/models/models.dart';

import '../blocs.dart';

class SelectionBloc extends Bloc<SelectionEvent, SelectionState> {
  final TabBloc tabBloc;
  final VersesBloc versesBloc;
  StreamSubscription tabSubscription;

  SelectionBloc({
    @required this.tabBloc,
    @required this.versesBloc,
  }) : super(SelectionState({})) {
    tabSubscription = tabBloc.listen((state) {
      add(BoxUpdated(state));
    });
  }

  @override
  Stream<SelectionState> mapEventToState(SelectionEvent event) async* {
    if (event is SelectionUpdated) {
      yield SelectionState(event.selection);
    } else if (event is BoxUpdated) {
      yield SelectionState({});
    } else if (event is SearchActivated) {
      yield state.copyWith(isSearchActive: true);
    } else if (event is SearchDeactivated) {
      yield state.copyWith(isSearchActive: false);
    } else if (event is TagsChanged) {
      yield* _mapTagsChangedToState(event);
    }
  }

  Stream<SelectionState> _mapTagsChangedToState(
    TagsChanged event,
  ) async* {
    final verses = state.selection.values.map((verse) {
      final tags = Map.of(verse.tags);
      event.tagSelection.forEach((tag, value) {
        if (value == true && !tags.containsKey(tag.id)) {
          tags[tag.id] = tag.text;
        } else if (value == false && tags.containsKey(tag.id)) {
          tags.remove(tag.id);
        }
      });
      return verse.copyWith(tags: tags);
    }).toList();
    this.versesBloc.add(EntitiesUpdated(verses));
    yield SelectionState(Map.fromIterable(verses,
        key: (verse) => verse.id, value: (verse) => verse));
  }

  @override
  Future<void> close() {
    tabSubscription.cancel();
    return super.close();
  }
}
