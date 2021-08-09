import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository_core/repository_core.dart';

Account? currentAccount(BuildContext ctx) {
  final EntitiesState<AccountEntity>? state = BlocProvider.of<AccountsBloc>(ctx).state;
  return state is AccountsLoadSuccess ? state.currentAccount : null;
}
