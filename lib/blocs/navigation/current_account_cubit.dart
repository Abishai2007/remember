

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/models.dart';

class CurrentAccountState extends Equatable {
  final Account? prev;
  final Account? next;

  CurrentAccountState(this.prev, this.next);

  @override
  // TODO: implement props
  List<Object?> get props => [prev, next];
}


class CurrentAccount extends Cubit<CurrentAccountState> {

  CurrentAccount() : super(CurrentAccountState(null, null));

  void push(Account? account) {
    emit(CurrentAccountState(state.next, account));
  }
}