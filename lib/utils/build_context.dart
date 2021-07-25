import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';

Account currentAccount(BuildContext ctx) {
  final state = BlocProvider.of<AccountsBloc>(ctx)?.state;
  return state is AccountsLoadSuccess ? state.currentAccount : null;
}
