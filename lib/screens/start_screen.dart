import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/routes.dart';
import 'package:remem_me/widgets/start/basic_info.dart';
import 'package:remem_me/widgets/user/user_form.dart';
import 'package:repository_http/repository_http.dart';
import 'package:message_core/message_core.dart';

class StartScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _StartScreenState();
  }
}

class _StartScreenState extends State<StartScreen> {
  StreamSubscription<AuthState> accountsBlocSubscription;

  @override
  void initState() {
    super.initState();
    accountsBlocSubscription =
        BlocProvider.of<AuthBloc>(context).stream.listen((state) {
      if (state is LoginSuccess) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          Navigator.of(context).pushReplacementNamed(RememMeRoutes.home);
        });
      } else if (state is LoginFailure) {
        login(context, state);
      } else if (state is RegisterFailure) {
        register(context, state);
      } else if (state is RegisterSuccess) {
        MessageService().info(state.message);
      }
    });
  }

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<AuthBloc, AuthState>(builder: (ctx, state) {
      return Scaffold(
          appBar: AppBar(title: Text('Bible Memory: Remember Me')),
          body: BasicInfo(
              authState: state,
              onLogin: () => login(ctx, state),
              onRegister: () => register(ctx, state)));
    });
  }

  Future<void> login(BuildContext ctx, AuthState state) {
    return showDialog<void>(
        context: context,
        builder: (BuildContext context) {
          return UserForm(
            errorMessage:
                state is AuthMessageState ? state.message : 'No login error',
            // todo: evaluate AuthFailure state
            repeatPassword: false,
            titleL10nKey: 'Connect to remem.me',
            submitL10nKey: 'User.login',
            onSubmit: (credentials) {
              BlocProvider.of<AuthBloc>(ctx).add(LoggedIn(
                  email: credentials['email'],
                  password: credentials['password']));
              Navigator.of(ctx).pop();
            },
          );
        });
  }

  Future<void> register(BuildContext ctx, AuthState state) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return UserForm(
          errorMessage:
              state is AuthMessageState ? state.message : 'No register error',
          // todo: evaluate AuthFailure state
          repeatPassword: true,
          titleL10nKey: 'Register on remem.me',
          submitL10nKey: 'User.register',
          onSubmit: (credentials) {
            BlocProvider.of<AuthBloc>(ctx).add(Registered(
                email: credentials['email'],
                password: credentials['password']));
            Navigator.of(ctx).pop();
          },
        );
      },
    );
  }

  @override
  void dispose() {
    accountsBlocSubscription.cancel();
    super.dispose();
  }
}
