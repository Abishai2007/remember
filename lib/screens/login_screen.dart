import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/accounts/accounts.dart';
import 'package:remem_me/blocs/entities/entities_state.dart';
import 'package:remem_me/routes.dart';
import 'package:remem_me/widgets/user/user.dart';
import 'package:repository_core/repository_core.dart';
import 'package:repository_http/repository_http.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _LoginScreenState();
  }
}

class _LoginScreenState extends State<LoginScreen> {
  StreamSubscription<EntitiesState<AccountEntity>> accountsBlocSubscription;

  @override
  void initState() {
    super.initState();
    accountsBlocSubscription =
        BlocProvider.of<AccountsBloc>(context).listen((state) {
      if (state is AccountsLoadSuccess && state.currentAccount != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          Navigator.of(context).pushReplacementNamed(RememMeRoutes.home);
        });
      }
    });
  }

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<AuthBloc, AuthState>(
        builder: (ctx, state) {
      return Scaffold(
          appBar: AppBar(title: Text('Connect to remem.me')),
          body: UserForm(
            errorMessage: 'No login error',  // todo: evaluate AuthFailure state
            repeatPassword: false,
            actionL10nKey: 'User.login',
            onAction: (credentials) {
              BlocProvider.of<AuthBloc>(ctx).add(LoggedIn(
                  email: credentials['email'],
                  password: credentials['password']));
            },
          ));
    });
  }

  @override
  void dispose() {
    accountsBlocSubscription.cancel();
    super.dispose();
  }
}
