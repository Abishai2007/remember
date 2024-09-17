import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/routers/app_route_path.dart';
import 'package:remem_me/widgets/start/basic_info.dart';
import 'package:remem_me/widgets/user/user_form.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:repository/repository.dart';

import '../util/build_context.dart';

class  StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext ctx) {
    return BlocConsumer<UserBloc, UserState>(
      bloc: di<UserBloc>(),
      listener: (ctx, state) {
        if (state is LogInFeedback || state is ForgotPasswordFeedback) {
          logIn(ctx, state);
        } else if (state is SignUpFeedback) {
          signUp(ctx, state);
        }
      },
      builder: (ctx, state) {
        return Scaffold(
            appBar: AppBar(
              actions: [
                TextButton(
                  key: const ValueKey('loginButton'),
                  style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(16.0)),
                  child: Text(L10n.of(ctx).t8('Auth.login').toUpperCase()),
                  onPressed: () => logIn(ctx, state),
                ),
                IconButton(
                  tooltip: L10n.of(ctx).t8('Documentation.title'),
                  onPressed: launchDocumentation(ctx, path: 'accounts/'),
                  icon: const Icon(Icons.help_outline_rounded),
                ),
                if (kDebugMode)
                  const Setting(
                    l10nKey: 'Settings.title',
                    form: ServerSettingForm(),
                    isCollapsed: true,
                  ),
              ],
            ),
            body: Stack(children: [
              Column(children: [
                Expanded(
                    child: BasicInfo(
                        userState: state,
                        onLogin: () => BlocProvider.of<NavigationCubit>(ctx).go(CollectionsPath()),
                        onRegister: () => signUp(ctx, state))),

              ]),
              if(state is UserInProgress) const LoadingIndicator(),
            ]));
      },
    );
  }

  Future<void> logIn(BuildContext ctx, UserState state) {
    return showDialog<void>(
        context: ctx,
        builder: (BuildContext context) {
          return Dialog(
              child: UserForm(
            errors: state is LogInFeedback || state is ForgotPasswordFeedback
                ? (state as UserFeedback).messages
                : {},
            initialValues: state.credentials,
            hasRepeatPassword: false,
            titleL10nKey: 'User.login.title',
            submitL10nKey: 'User.login.submit',
            onSubmit: (credentials) {
              BlocProvider.of<UserBloc>(ctx).add(LoggedIn(
                  email: credentials['email']!,
                  password: credentials['password']!));
              Navigator.of(ctx).pop();
            },
            onForgotPassword: (credentials) {
              BlocProvider.of<UserBloc>(ctx)
                  .add(PasswordForgotten(email: credentials['email']!));
              Navigator.of(ctx).pop();
            },
          ));
        });
  }

  Future<void> signUp(BuildContext ctx, UserState state) {
    return showDialog<void>(
      context: ctx,
      builder: (BuildContext context) {
        return Dialog(
            child: UserForm(
          errors: state is SignUpFeedback ? state.messages : {},
          initialValues: state.credentials,
          hasRepeatPassword: true,
          titleL10nKey: 'User.register.title',
          submitL10nKey: 'User.register.submit',
          onSubmit: (credentials) {
            BlocProvider.of<UserBloc>(ctx).add(SignedUp(
                email: credentials['email']!,
                password: credentials['password']!));
            Navigator.of(ctx).pop();
          },
        ));
      },
    );
  }

  Future<void> resetPassword(BuildContext ctx, UserState state) {
    return showDialog<void>(
      context: ctx,
      builder: (BuildContext context) {
        return Dialog(
            child: UserForm(
          errors: state is ForgotPasswordFeedback ? state.messages : {},
          initialValues: state.credentials,
          hasRepeatPassword: true,
          titleL10nKey: 'User.register.title',
          submitL10nKey: 'User.register.submit',
          onSubmit: (credentials) {
            BlocProvider.of<UserBloc>(ctx).add(SignedUp(
                email: credentials['email']!,
                password: credentials['password']!));
            Navigator.of(ctx).pop();
          },
        ));
      },
    );
  }
}
