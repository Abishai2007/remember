import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:remem_me/routers/routers.dart';
import 'package:remem_me/screens/screens.dart';
import 'package:repository/repository.dart';

import '../blocs/blocs.dart';
import '../paths/paths.dart';

class OuterRouterDelegate extends RouterDelegate<AppRoutePath>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<AppRoutePath> {

  @override
  final GlobalKey<NavigatorState> navigatorKey = outerNavigatorKey;

  final NavigationCubit _nav = di<NavigationCubit>();

  OuterRouterDelegate() {
    _nav.stream.listen((event) => notifyListeners());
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
                    else if (auth is Access ||
                        path is CollectionsPath ||
                        path is SettingsPath)
                      MaterialPage(child: BaseScreen(_nav))
                    else
                      _start(ctx, path),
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

  @override
  Future<void> setNewRoutePath(AppRoutePath configuration) async {
    _nav.go(configuration, propagates: true);
  }

  Page _start(BuildContext ctx, AppRoutePath path) {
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
              value: di<AuthBloc>()..add(AuthLoadedFromSettings())),
          BlocProvider<ConnectivityCubit>.value(value: di<ConnectivityCubit>()),
          BlocProvider<CurrentAccount>.value(value: di<CurrentAccount>()),
          BlocProvider<NavigationCubit>.value(value: _nav),
          BlocProvider<ReplicationBloc>.value(value: di<ReplicationBloc>())
        ],
        child: MultiRepositoryProvider(
          providers: [
            RepositoryProvider<AccountsRepository>.value(
                value: di<EntitiesRepository<AccountEntity>>()
                    as AccountsRepository),
            RepositoryProvider<VersesRepository>.value(
                value:
                    di<EntitiesRepository<VerseEntity>>() as VersesRepository),
            RepositoryProvider<TagsRepository>.value(
                value: di<EntitiesRepository<TagEntity>>() as TagsRepository),
          ],
          child: MultiBlocProvider(providers: [
            BlocProvider<AccountsBloc>.value(value: di<AccountsBloc>()),
            BlocProvider<VersesBloc>.value(value: di<VersesBloc>()),
            BlocProvider<TagsBloc>.value(value: di<TagsBloc>()),
            BlocProvider<ScoresBloc>.value(value: di<ScoresBloc>()),
            BlocProvider<UndoBloc>.value(value: di<UndoBloc>()),
            BlocProvider<TaggedVersesBloc>.value(value: di<TaggedVersesBloc>()),
          ], child: child),
        ));
  }
}
