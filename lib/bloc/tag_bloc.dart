import 'package:remem_me/database/database.dart';
import 'package:remem_me/repository/tag_repository.dart';
import 'package:rxdart/rxdart.dart';

import 'bloc_provider.dart';
import 'preference_bloc.dart';

/// Business logic for tag management page
class TagBloc extends BlocBase {
  TagBloc(this.prefs) {
    setTags([]);
    fetchTags();
  }

  final _tagRepository = TagRepository.instance;
  final PreferenceBloc prefs;

  @override
  void dispose() {
    _tagController.close();
  }


  // CONTROLLERS

  final _tagController = BehaviorSubject<List<Tag>>();

  // STREAMS

  Observable<List<Tag>> get list$ => _tagController.stream;

  // SINKS

  Function(List<Tag>) get setTags => _tagController.sink.add;

  fetchTags() async {
    final int deckId = prefs.getInt('prefCurrentDeck');
    if(deckId != null) {
      final tags = await _tagRepository.list(deckId);
      setTags(tags);
    }

}
}