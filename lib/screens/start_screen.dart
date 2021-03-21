import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/accounts/accounts.dart';
import 'package:remem_me/routes.dart';
import 'package:remem_me/widgets/start/basic_info.dart';

class StartScreen extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    BlocProvider.of<AccountsBloc>(ctx).listen((state) {
      if(state is AccountsLoadSuccess && state.currentAccount != null) {
        Navigator.of(ctx).pushReplacementNamed(RememMeRoutes.home);
      }
    });
    return Scaffold(
      body: BasicInfo()
    );
  }

}