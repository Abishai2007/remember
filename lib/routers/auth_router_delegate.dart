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
import '../models/models.dart';
import '../services/replication_service.dart';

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
            builder: (BuildContext ctx, AuthState auth) =>
                Navigator(
                  key: navigatorKey,
                  pages: [
                    if (nav.state is ResetPasswordPath)
                      _resetPassword(ctx, nav.state as ResetPasswordPath)
                    else
                      if (nav.state is RegisterSuccessPath)
                        _registerSuccess(ctx)
                      else
                        if (nav.state is RegisterErrorPath)
                          _registerError(ctx)
                        else
                          if (auth is LoginSuccess ||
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
          BlocProvider(create: _authBloc),
          BlocProvider(create: (_) => ConnectivityCubit()),
          BlocProvider.value(value: nav),
        ],
        child: BlocProvider(
            create: _replicationBloc,
            child: Provider(
                create: (ctx) => HttpService(),
                child: MultiRepositoryProvider(
                    providers: [
                      RepositoryProvider<AccountsRepository>(
                          create: _accountsRepo),
                      RepositoryProvider<VersesRepository>(create: _versesRepo),
                      RepositoryProvider<TagsRepository>(create: _tagsRepo),
                    ],
                    child: BlocProvider(
                      create: _accountsBloc,
                      child: MultiBlocProvider(
                        providers: [
                          BlocProvider(
                            lazy: false,
                            create: _versesBloc,
                          ),
                          BlocProvider(
                            lazy: false,
                            create: _tagsBloc,
                          ),
                          BlocProvider(
                            lazy: false,
                            create: _scoresBloc,
                          ),
                          //BlocProvider(
                          //  create: _ttsBloc,
                          //),
                        ],
                        child: BlocProvider<TaggedVersesBloc>(
                            create: _taggedVersesBloc, child: child),
                      ),
                    )))));
  }

  TaggedVersesBloc _taggedVersesBloc(ctx) =>
      TaggedVersesBloc(
          versesBloc: BlocProvider.of<VersesBloc>(ctx),
          tagsBloc: BlocProvider.of<TagsBloc>(ctx));

  TagsRepository _tagsRepo(BuildContext ctx) {
    final httpRepo = TagsRepositoryHttp(
        ctx
            .read<AuthBloc>()
            .service, ctx.read<HttpService>());
    return kIsWeb
        ? httpRepo
        : TagsRepositoryRpl(TagsRepositoryHive(), httpRepo,
        onUpdate: () =>
            ctx
                .read<ReplicationBloc>()
                .add(RplQueued())); // todo: don't update on login
  }

  AccountsRepository _accountsRepo(BuildContext ctx) {
    return AccountsRepositoryHttp(
        ctx
            .read<AuthBloc>()
            .service, ctx.read<HttpService>());
  }

  VersesRepository _versesRepo(BuildContext ctx) {
    final httpRepo = VersesRepositoryHttp(
        ctx
            .read<AuthBloc>()
            .service, ctx.read<HttpService>());
    return kIsWeb
        ? httpRepo
        : VersesRepositoryRpl(VersesRepositoryHive(), httpRepo,
        onUpdate: () => ctx.read<ReplicationBloc>().add(RplQueued()));
  }

  ScoresBloc _scoresBloc(BuildContext ctx) {
    final httpRepo = ScoresRepositoryHttp(
        ctx
            .read<AuthBloc>()
            .service, ctx.read<HttpService>());
    final bloc = ScoresBloc(
        scoresRepository: kIsWeb
            ? httpRepo
            : ScoresRepositoryRpl(ScoresRepositoryHive(), httpRepo,
            onUpdate: () => ctx.read<ReplicationBloc>().add(RplQueued())),
        accountsBloc: BlocProvider.of<AccountsBloc>(ctx));
    if (!kIsWeb)
      ReplicationService()
          .register(ScoreEntity, Replicator<ScoreEntity>(ScoreEntity, bloc));
    return bloc;
  }

  TagsBloc _tagsBloc(BuildContext ctx) {
    final bloc = TagsBloc(
        tagsRepository: RepositoryProvider.of<TagsRepository>(ctx),
        accountsBloc: BlocProvider.of<AccountsBloc>(ctx));
    if (!kIsWeb)
      ReplicationService()
          .register(TagEntity, Replicator<TagEntity>(TagEntity, bloc));
    return bloc;
  }

  VersesBloc _versesBloc(BuildContext ctx) {
    final bloc = VersesBloc(
        versesRepository: RepositoryProvider.of<VersesRepository>(ctx),
        accountsBloc: BlocProvider.of<AccountsBloc>(ctx));
    if (!kIsWeb)
      ReplicationService()
          .register(VerseEntity, Replicator<VerseEntity>(VerseEntity, bloc));
    return bloc;
  }

  AccountsBloc _accountsBloc(BuildContext ctx) {
    final bloc = AccountsBloc(
        authBloc: BlocProvider.of<AuthBloc>(ctx),
        rplBloc: BlocProvider.of<ReplicationBloc>(ctx),
        connectivityBloc: BlocProvider.of<ConnectivityCubit>(ctx),
        accountsRepository: RepositoryProvider.of<AccountsRepository>(ctx));
    if (!kIsWeb)
      ReplicationService().register(
          AccountEntity, Replicator<AccountEntity>(AccountEntity, bloc));
    return bloc;
  }

  AuthBloc _authBloc(BuildContext ctx) =>
      AuthBloc()
        ..add(AuthLoadedFromSettings());

  ReplicationBloc _replicationBloc(BuildContext ctx) =>
      ReplicationBloc(BlocProvider.of<AuthBloc>(ctx));

// TtsBloc _ttsBloc(BuildContext ctx) =>
//    TtsBloc();
}
