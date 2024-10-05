import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:repository/repository.dart';

import '../blocs/blocs.dart';
import '../models/models.dart';
import '../routers/routers.dart';
import '../screens/screens.dart';
import 'navigators.dart';

class BaseNavigator<T extends AppRoutePath> extends StatelessWidget {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  final T deprecatedPath;
  final void Function() onNotify;

  const BaseNavigator(this.deprecatedPath, {super.key, required this.onNotify});

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      pages: [
        if (deprecatedPath is AccountBinPath)
          FadeAnimationPage(
            child: _accountBin(context),
            key: const ValueKey('AccountBinPage'),
          ),
        if (deprecatedPath is ScoresPath)
          const FadeAnimationPage(
            child: ScoresScreen(),
            key: ValueKey('ScoresPage'),
          ),
        if (deprecatedPath is StylesPath)
          const FadeAnimationPage(
            child: StylesScreen(),
            key: ValueKey('StylesPage'),
          ),
        if (deprecatedPath is VerseBinPath)
          FadeAnimationPage(
            child: _verseBin(context, di<CurrentAccount>().state!),
            key: const ValueKey('VerseBinPage'),
          ),
      ],
      onPopPage: popPage,
    );
  }

  bool popPage(Route route, result) {
    onNotify();
    return route.didPop(result);
  }

  Widget _accountBin(BuildContext ctx) =>
      BlocProvider<BinBloc<AccountEntity, AccountEntity>>(
          create: (ctx) => BinBloc<AccountEntity, AccountEntity>(
                initialState: BinLoadInProgress<AccountEntity>(),
                repository: di<EntitiesRepository<AccountEntity>>(),
                entitiesBloc: BlocProvider.of<AccountsBloc>(ctx),
              )..add(const BinLoaded<AccountEntity>()),
          child: const BinScreen<AccountEntity, AccountEntity>(
              typeIcon: Icons.folder_shared_rounded));

  Widget _verseBin(BuildContext ctx, Account account) =>
      BlocProvider<BinBloc<VerseEntity, Verse>>(
          create: (ctx) => BinBloc<VerseEntity, Verse>(
                initialState: BinLoadInProgress<VerseEntity>(),
                repository: RepositoryProvider.of<VersesRepository>(ctx),
                entitiesBloc: BlocProvider.of<VersesBloc>(ctx),
              )..add(BinLoaded<VerseEntity>(account: account)),
          child: const BinScreen<VerseEntity, Verse>(
              typeIcon: Icons.menu_book_rounded));
}
