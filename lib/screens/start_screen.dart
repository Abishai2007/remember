import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/accounts/accounts.dart';
import 'package:remem_me/blocs/entities/entities_state.dart';
import 'package:remem_me/routes.dart';
import 'package:remem_me/widgets/start/basic_info.dart';
import 'package:repository_core/repository_core.dart';

class StartScreen extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<AccountsBloc, EntitiesState<AccountEntity>>(
        builder: (ctx, state) {
      if (state is AccountsLoadSuccess && state.currentAccount != null) {
        Future.microtask(
            () => Navigator.of(ctx).pushReplacementNamed(RememMeRoutes.home));
      }
      // _bloc.dispatch(NavigationComplete()); // to reset the state and avoid an infinite loop
      return Scaffold(body: BasicInfo());
    });
  }
}
