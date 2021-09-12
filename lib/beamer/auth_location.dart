import 'package:beamer/beamer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/navigation/navigation.dart';
import 'package:remem_me/screens/base_screen.dart';
import 'package:repository_http/repository_http.dart';
import 'package:http/http.dart' as http;

import '../screens/screens.dart';

class AuthLocation extends BeamLocation<BeamState> {
  static const home = '/';
  static const registerSuccess = '/register-success';
  static const registerError = '/register-error';
  static const resetPassword = '/reset-password';
  static const start = '/start';

  AuthLocation(RouteInformation routeInformation) : super(routeInformation);

  @override
  List<String> get pathPatterns => ['/*'];

  @override
  List<BeamPage> buildPages(BuildContext ctx, BeamState state) {
    final top = topPage(ctx, state);
    return [
      if (state.uri.pathSegments.contains(start.substring(1)))
        BeamPage(
          key: ValueKey(start),
          title: 'Start',
          child: StartScreen(),
        ),
      if (top != null) top,
    ];
  }

  BeamPage? topPage(BuildContext ctx, BeamState state) {
    if (state.uri.pathSegments.contains(resetPassword.substring(1))) {
      return BeamPage(
          child: BlocProvider<ResetPasswordBloc>(
              create: (ctx) {
                return ResetPasswordBloc(
                    service: PasswordService(http.Client()),
                    uidb64: state.uri.queryParameters['uidb64']!,
                    token: state.uri.queryParameters['token']!);
              },
              child: ResetPasswordScreen()));
    } else if (state.uri.pathSegments.contains(registerError.substring(1))) {
      return BeamPage(
          child: MessageScreen(messages: {
        'messages': [L10n.of(ctx)!.t8('User.register.error.summary')!]
      }, title: L10n.of(ctx)!.t8('User.register.error.title')));
    } else if (state.uri.pathSegments.contains(registerSuccess.substring(1))) {
      return BeamPage(
          child: MessageScreen(messages: {
        'messages': [L10n.of(ctx)!.t8('User.register.success.summary')!]
      }, title: L10n.of(ctx)!.t8('User.register.success.title')));
    } else if (!state.uri.pathSegments.contains(start.substring(1))){
      return BeamPage(
        key: ValueKey(home),
        title: 'Home',
        child: SizedBox.shrink(),
      );
    }
  }
}
