

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/models/models.dart';


class UndoCubit extends Cubit<List<Undoable>> {
  UndoCubit() : super([]);

  void push(Undoable undoable) {
    emit([undoable]);
  }

  Undoable pop({Type? type}) {
    Undoable result = state.first;
    emit([]);
    return result;
  }

  bool hasNext({Type? type}) {
    return state.isNotEmpty;
  }
}