import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/models/models.dart';

import '../blocs.dart';

class SelectionBloc extends Bloc<SelectionEvent, Map<int, Verse>> {
  final TabBloc tabBloc;
  final VersesBloc versesBloc;
  StreamSubscription tabSubscription;

  SelectionBloc({@required this.tabBloc, @required this.versesBloc,}) : super({}) {
    tabSubscription = tabBloc.listen((state) {
      add(BoxUpdated(state));
    });
  }

  @override
  Stream<Map<int, Verse>> mapEventToState(SelectionEvent event) async* {
    if (event is SelectionUpdated) {
      yield event.verses;
    } else if (event is BoxUpdated) {
      yield {};
    } else if (event is TagsChanged) {
      yield* _mapTagsChangedToState(event);
    }
    /*else if(event is SelectionEntryUpdated) {
      final updatedSelection = Map<int, Verse>.of(state);
      updatedSelection[event.verse.id] = event.verse;
      yield updatedSelection;
    }*/
  }

  Stream<Map<int, Verse>> _mapTagsChangedToState(
    TagsChanged event,
  ) async* {
   final verses = state.values.map((verse) {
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
   yield Map.fromIterable(verses, key: (verse) => verse.id, value: (verse) => verse);
  }

  @override
  Future<void> close() {
    tabSubscription.cancel();
    return super.close();
  }
}
