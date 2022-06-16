

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';

import '../entities/entities_event.dart';


class UndoCubit<T extends Entity> extends Cubit<List<Undone<T>>> {
  UndoCubit() : super([]);

  void push(Undone<T> undone) {
    emit([undone]);
  }

  Undone pop() {
    Undone result = state.first;
    emit([]);
    return result;
  }

  bool hasNext() {
    return state.isNotEmpty;
  }
}