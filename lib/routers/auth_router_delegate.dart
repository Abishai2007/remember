import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:remem_me/routers/routers.dart';
import 'package:remem_me/screens/screens.dart';
import 'package:repository/repository.dart';

import '../blocs/blocs.dart';
import '../services/replication_service.dart';
import '../services/replicator.dart';

class AuthRouterDelegate extends RouterDelegate<AppRoutePath>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<AppRoutePath> {
  final GlobalKey<NavigatorState> navigatorKey;

  /*AppState appState = AppState();*/
  NavigationCubit nav = NavigationCubit();

  AuthRouterDelegate() : navigatorKey = GlobalKey<NavigatorState>() {
    // appState.addListener(notifyListeners);
    nav.stream.listen((event) => notifyListeners());
  }

  AppRoutePath get currentConfiguration {
    return nav.state;
  }

  @override
  Widget build(BuildContext ctx) {
    return _topLevelProviders(
        child: BlocBuilder<AuthBloc, AuthState>(
            builder: (BuildContext ctx, AuthState auth) => Navigator(
                  key: navigatorKey,
                  pages: [
                    if (nav.state is ResetPasswordPath)
                      _resetPassword(ctx, nav.state as ResetPasswordPath)
                    else if (nav.state is RegisterSuccessPath)
                      _registerSuccess(ctx)
                    else if (nav.state is RegisterErrorPath)
                      _registerError(ctx)
                    else if (auth is LoginSuccess ||
                        nav.state is CollectionsPath)
                      MaterialPage(child: BaseScreen(nav))
                    else
                      MaterialPage(child: StartScreen()),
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
  Future<void> setNewRoutePath(AppRoutePath path) async {
    nav.go(path);
  }

  Page _registerSuccess(BuildContext ctx) {
    return MaterialPage(
        child: MessageScreen(messages: {
      'messages': [L10n.of(ctx).t8('User.register.success.summary')]
    }, title: L10n.of(ctx).t8('User.register.success.title')));
  }

  Page _registerError(BuildContext ctx) {
    return MaterialPage(
        child: MessageScreen(messages: {
      'messages': [L10n.of(ctx).t8('User.register.error.summary')]
    }, title: L10n.of(ctx).t8('User.register.error.title')));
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
            child: ResetPasswordScreen()));
  }

  /// Provide top level blocs here, others in routes
  Widget _topLevelProviders({required Widget child}) {
    return MultiBlocProvider(
        providers: [
          BlocProvider(
              create: (_) =>
                  inject.get<AuthBloc>()..add(AuthLoadedFromSettings())),
          BlocProvider(create: (_) => inject.get<ConnectivityCubit>()),
          BlocProvider(create: (_) => inject.get<CurrentAccount>()..init()),
          BlocProvider.value(value: nav),
          BlocProvider(create: (_) => inject.get<ReplicationBloc>())
        ],
        child: MultiRepositoryProvider(
          providers: [
            RepositoryProvider<AccountsRepository>(
                create: (_) => inject.get<EntitiesRepository<AccountEntity>>()
                    as AccountsRepository),
            RepositoryProvider<VersesRepository>(
                create: (_) => inject.get<EntitiesRepository<VerseEntity>>()
                    as VersesRepository),
            RepositoryProvider<TagsRepository>(
                create: (_) => inject.get<EntitiesRepository<TagEntity>>()
                    as TagsRepository),
          ],
          child: MultiBlocProvider(
            providers: [
              BlocProvider<AccountsBloc>(
                  create: (_) => inject.get<AccountsBloc>()),
              BlocProvider<VersesBloc>(create: (_) => inject.get<VersesBloc>()),
              BlocProvider<TagsBloc>(create: (_) => inject.get<TagsBloc>()),
              BlocProvider<ScoresBloc>(create: (_) => inject.get<ScoresBloc>()),
              BlocProvider<UndoBloc>(create: (_) => inject.get<UndoBloc>()),
            ],
            child: BlocProvider<TaggedVersesBloc>(
                create: _taggedVersesBloc, child: child),
          ),
        ));
  }

  TaggedVersesBloc _taggedVersesBloc(ctx) => TaggedVersesBloc(
      versesBloc: BlocProvider.of<VersesBloc>(ctx),
      tagsBloc: BlocProvider.of<TagsBloc>(ctx));
}
