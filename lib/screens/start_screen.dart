import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/accounts/accounts.dart';
import 'package:remem_me/blocs/entities/entities_state.dart';
import 'package:remem_me/routes.dart';
import 'package:remem_me/widgets/start/basic_info.dart';
import 'package:repository_core/repository_core.dart';

class StartScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _StartScreenState();
  }
}

class _StartScreenState extends State<StartScreen> {
  StreamSubscription<EntitiesState<AccountEntity>> accountsBlocSubscription;

  @override
  void initState() {
    super.initState();
    accountsBlocSubscription = BlocProvider.of<AccountsBloc>(context).listen((state) {
      if (state is AccountsLoadSuccess && state.currentAccount != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          Navigator.of(context).pushReplacementNamed(RememMeRoutes.home);
        });
      }
    });
  }

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<AccountsBloc, EntitiesState<AccountEntity>>(
        builder: (ctx, state) {
      return Scaffold(
          appBar: AppBar(title: Text('Bible Memory: Remember Me')),
          body: BasicInfo());
    });
  }

  @override
  void dispose() {
    accountsBlocSubscription.cancel();
    super.dispose();
  }
}
