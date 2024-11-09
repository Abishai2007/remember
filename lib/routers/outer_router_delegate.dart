import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:remem_me/routers/routers.dart';
import 'package:remem_me/screens/screens.dart';
import 'package:repository/repository.dart';

import '../blocs/blocs.dart';
import '../paths/paths.dart';
import '../services/home_widget_service.dart';

class OuterRouterDelegate extends RouterDelegate<AppRoutePath>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<AppRoutePath> {
  @override
  final GlobalKey<NavigatorState> navigatorKey = outerNavigatorKey;

  final NavigationCubit _nav = I<NavigationCubit>();

  OuterRouterDelegate() {
    _nav.stream.listen((event) =>
        notifyListeners()); // do not notify if route pushed by browser back button
  }

  @override
  AppRoutePath get currentConfiguration {
    return _nav.state;
  }

  @override
  Widget build(BuildContext context) {
    final path = _nav.state;
    return _topLevelProviders(
        child: BlocBuilder<AuthBloc, AuthState>(
            builder: (BuildContext ctx, AuthState auth) => Navigator(
                  key: navigatorKey,
                  pages: [
                    if (path is ResetPasswordPath)
                      _resetPassword(ctx, path)
                    else if (auth is Access &&
                            // using 'is' because .runtimeType does not work with inheritance
                            (path is HomePath ||
                                path is TagsPath ||
                                path is SimplePath) ||
                        path is CollectionsPath ||
                        path is SettingsPath)
                      MaterialPage(child: BaseScreen(_nav))
                    else if (auth is! Access &&
                        (path is HomePath ||
                            path is TagsPath ||
                            path is SimplePath))
                      _redirectToLogin(path)
                    else
                      _logOutAndStart(ctx, auth),
                  ],
                  onPopPage: (route, result) {
                    if (!route.didPop(result)) {
                      return false;
                    }
                    notifyListeners();
                    return true;
                  },
                )));
  }

  Page _redirectToLogin(AppRoutePath path) {
    // Redirect to LoginPath
    WidgetsBinding.instance.addPostFrameCallback((_) {
      I<StartBloc>().add(LogInInitiated());
      _nav.go(LoginPath(redirectTo: path), propagates: true);
    });
    // temporarily show StartScreen until navigation has completed
    return const MaterialPage(child: StartScreen());
  }

  @override
  Future<void> setNewRoutePath(AppRoutePath configuration) async {
    _nav.go(configuration, propagates: true);
  }

  Page _logOutAndStart(BuildContext ctx, AuthState auth) {
    if(auth is Access) {
      if (kIsWeb) {
        BlocProvider.of<AuthBloc>(ctx).add(const Revoked());
      } else {
        BlocProvider.of<ReplicationBloc>(ctx).add(const RplLoggedOut());
        if (Platform.isAndroid) {
          HomeWidgetService().update([]);
        }
      }
    }
    return const MaterialPage(child: StartScreen());
  }

  Page _resetPassword(BuildContext ctx, ResetPasswordPath path) {
    return MaterialPage(
        child: BlocProvider<ResetPasswordBloc>(
            create: (ctx) {
              return ResetPasswordBloc(
                  service: PasswordService(http.Client()),
                  uidb64: path.uidb64,
                  token: path.token);
            },
            child: const ResetPasswordScreen()));
  }

  /// Provide top level blocs here, others in routes
  Widget _topLevelProviders({required Widget child}) {
    return MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(
              value: I<AuthBloc>()..add(AuthLoadedFromSettings())),
          BlocProvider<ConnectivityCubit>.value(value: I<ConnectivityCubit>()),
          BlocProvider<CurrentAccount>.value(value: I<CurrentAccount>()),
          BlocProvider<NavigationCubit>.value(value: _nav),
          BlocProvider<ReplicationBloc>.value(value: I<ReplicationBloc>())
        ],
        child: MultiRepositoryProvider(
          providers: [
            RepositoryProvider<AccountsRepository>.value(
                value: I<EntitiesRepository<AccountEntity>>()
                    as AccountsRepository),
            RepositoryProvider<VersesRepository>.value(
                value:
                    I<EntitiesRepository<VerseEntity>>() as VersesRepository),
            RepositoryProvider<TagsRepository>.value(
                value: I<EntitiesRepository<TagEntity>>() as TagsRepository),
          ],
          child: MultiBlocProvider(providers: [
            BlocProvider<AccountsBloc>.value(value: I<AccountsBloc>()),
            BlocProvider<VersesBloc>.value(value: I<VersesBloc>()),
            BlocProvider<TagsBloc>.value(value: I<TagsBloc>()),
            BlocProvider<ScoresBloc>.value(value: I<ScoresBloc>()),
            BlocProvider<UndoBloc>.value(value: I<UndoBloc>()),
            BlocProvider<TaggedVersesBloc>.value(value: I<TaggedVersesBloc>()),
          ], child: child),
        ));
  }
}
