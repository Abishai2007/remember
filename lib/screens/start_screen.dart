import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/widgets/start/basic_info.dart';
import 'package:remem_me/widgets/user/user_form.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:repository/repository.dart';

import '../paths/paths.dart';
import '../util/build_context.dart';

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext ctx) {
    return BlocConsumer<StartBloc, StartState>(
      bloc: I<StartBloc>(),
      listener: (ctx, state) {
        final auth = I<AuthBloc>().state;
        if (auth is NoAuth && state is LogInFeedback ||
            state is ForgotPasswordFeedback) {
          _logIn(ctx, state);
        } else if (state is SignUpFeedback) {
          _signUp(ctx, state);
        } else if (state is StartInfo) {
          _showInfo(ctx, state);
        }
      },
      builder: (ctx, state) {
        debugPrint('StartScreen.builder $state');
        return Scaffold(
            appBar: AppBar(
              actions: [
                TextButton(
                  key: const ValueKey('loginButton'),
                  style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(16.0)),
                  child: Text(L10n.of(ctx).t8('Auth.login').toUpperCase()),
                  onPressed: () => I<StartBloc>().add(LogInInitiated()),  // todo: update StartState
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
                        onLogin: () => BlocProvider.of<NavigationCubit>(ctx)
                            .go(CollectionsPath()),
                        onRegister: () =>  I<StartBloc>().add(SignUpInitiated()))),
              ]),
              if (state is StartInProgress) const LoadingIndicator(),
            ]));
      },
    );
  }

  Future<void> _logIn(BuildContext ctx, StartState state) {
    return showDialog<void>(
        context: ctx,
        builder: (BuildContext context) {
          return Dialog(
              child: UserForm(
            errors: state is LogInFeedback || state is ForgotPasswordFeedback
                ? (state as StartFeedback).messages
                : {},
            initialValues: state.credentials,
            hasRepeatPassword: false,
            titleL10nKey: 'User.login.title',
            submitL10nKey: 'User.login.submit',
            onSubmit: (credentials) {
              I<StartBloc>().add(LoggedIn(
                  email: credentials['email']!,
                  password: credentials['password']!));
              Navigator.of(ctx).pop();
            },
            onForgotPassword: (credentials) {
              I<StartBloc>()
                  .add(PasswordForgotten(email: credentials['email']!));
              Navigator.of(ctx).pop();
            },
          ));
        }).then((_) => I<StartBloc>().add(DialogDismissed()));
  }

  Future<void> _signUp(BuildContext ctx, StartState state) {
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
            I<StartBloc>().add(SignedUp(
                email: credentials['email']!,
                password: credentials['password']!));
            Navigator.of(ctx).pop();
          },
        ));
      },
    ).then((_) => I<StartBloc>().add(DialogDismissed()));
  }

  Future<void> resetPassword(BuildContext ctx, StartState state) {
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
            I<StartBloc>().add(SignedUp(
                email: credentials['email']!,
                password: credentials['password']!));
            Navigator.of(ctx).pop();
          },
        ));
      },
    ).then((_) => I<StartBloc>().add(DialogDismissed()));
  }

  Future<void> _showInfo(BuildContext ctx, StartInfo state) async {
    return showDialog<void>(
      context: ctx,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(state.title),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text(state.message),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(L10n.of(ctx).t8('Button.ok')),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    ).then((_) => I<StartBloc>().add(DialogDismissed()));
  }
}
