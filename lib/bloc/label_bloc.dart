import 'package:remem_me/model/label.dart';
import 'package:remem_me/repository/label_repository.dart';
import 'package:rxdart/rxdart.dart';

import 'bloc_provider.dart';
import 'preference_bloc.dart';

/// Business logic for label management page
class LabelBloc extends BlocBase {
  LabelBloc(this.prefs) {
    setLabels([]);
    fetchLabels();
  }

  final _labelRepository = LabelRepository.instance;
  final PreferenceBloc prefs;

  @override
  void dispose() {
    _labelController.close();
  }


  // CONTROLLERS

  final _labelController = BehaviorSubject<List<Label>>();

  // STREAMS

  Observable<List<Label>> get list$ => _labelController.stream;

  // SINKS

  Function(List<Label>) get setLabels => _labelController.sink.add;

  fetchLabels() async {
    final int collectionId = prefs.getInt('prefCurrentCollection');
    if(collectionId != null) {
      final labels = await _labelRepository.list(collectionId);
      setLabels(labels);
    }

}
}