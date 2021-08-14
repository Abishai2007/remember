import 'package:flutter/material.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/utils/build_context.dart';
import 'package:remem_me/widgets/user/user.dart';

class ResetPasswordScreen extends StatelessWidget {

  const ResetPasswordScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
        appBar: AppBar(
          title: Text(L10n.of(ctx)!.t8('Start.title')!),
          actions: [
            IconButton(
                onPressed: launchDocumentation(ctx),
                icon: Icon(Icons.info_outline_rounded))
          ],
        ),
        body: UserForm(
          // errors: state is ForgotPasswordFailure ? state.messages : {},
          /*initialValues: state is AuthMessageState
              ? {
            'email': state.credentials['email'],
            'password': state.credentials['password']
          }
              : const {},*/
          initialValues: {},
          hasRepeatPassword: true,
          titleL10nKey: 'User.register.title',
          submitL10nKey: 'User.register.submit',
          onSubmit: (credentials) {
            /*BlocProvider.of<AuthBloc>(ctx).add(Registered(
                email: credentials['email']!,
                password: credentials['password']!));
            Navigator.of(ctx).pop();*/
          },
        ));
  }
}
