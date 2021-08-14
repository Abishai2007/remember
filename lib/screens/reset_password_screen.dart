import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/utils/build_context.dart';
import 'package:remem_me/widgets/user/user.dart';
import 'package:repository_http/repository_http.dart';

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
        body: BlocBuilder<ResetPasswordBloc, ResetPasswordState>(
            builder: (BuildContext ctx, ResetPasswordState state) {
          return UserForm(
            initialValues: state is ResetPasswordFailure
                ? {'password': state.password}
                : const {},
            hasUsername: false,
            hasRepeatPassword: true,
            titleL10nKey: 'User.resetPassword.title',
            submitL10nKey: 'User.resetPassword.submit',
            onSubmit: (credentials) {
              BlocProvider.of<ResetPasswordBloc>(ctx)
                  .add(PasswordSubmitted(credentials['password']!));
            },
          );
        }));
  }
}
