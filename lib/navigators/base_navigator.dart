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
  final T path;
  final void Function() onNotify;

  const BaseNavigator(this.path, {super.key, required this.onNotify});

  @override
  Widget build(BuildContext ctx) {
    return Navigator(
      key: navigatorKey,
      pages: [
        if (path is AccountCreatePath)
          FadeAnimationPage(
            child: _accountCreate(ctx),
            key: const ValueKey('AccountCreatePage'),
          ),
        if (path is AccountBinPath)
          FadeAnimationPage(
            child: _accountBin(ctx),
            key: const ValueKey('AccountBinPage'),
          ),
        if (path is AccountEditPath)
          FadeAnimationPage(
            child: _accountEdit(ctx, di<CurrentAccount>().state!),
            key: const ValueKey('AccountEditPage'),
          ),
        if (path is ScoresPath)
          const FadeAnimationPage(
            child: ScoresScreen(),
            key: ValueKey('ScoresPage'),
          ),
        if (path is SettingsPath)
          const FadeAnimationPage(
            child: SettingsScreen(),
            key: ValueKey('SettingsPage'),
          ),
        if (path is StylesPath)
          const FadeAnimationPage(
            child: StylesScreen(),
            key: ValueKey('StylesPage'),
          ),
        if (path is VerseBinPath)
          FadeAnimationPage(
            child: _verseBin(ctx, di<CurrentAccount>().state!),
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

  Widget _accountCreate(BuildContext ctx) =>
      EditAccountScreen(onSave: (context, entity) async {
        await di
            .get<EntitiesRepository<AccountEntity>>()
            .create(entity);
        await di<CurrentAccount>().setEntity(entity);
        BlocProvider.of<AccountsBloc>(ctx)
            .add(EntitiesAdded<AccountEntity>([entity], persist: false));
        BlocProvider.of<NavigationCubit>(ctx).goHome();
      });

  Widget _accountBin(BuildContext ctx) => BlocProvider<BinBloc<AccountEntity, AccountEntity>>(
      create: (ctx) => BinBloc<AccountEntity, AccountEntity>(
            initialState: BinLoadInProgress<AccountEntity>(),
            repository: di<EntitiesRepository<AccountEntity>>(),
            entitiesBloc: BlocProvider.of<AccountsBloc>(ctx),
          )..add(const BinLoaded<AccountEntity>()),
      child: const BinScreen<AccountEntity, AccountEntity>(typeIcon: Icons.folder_shared_rounded));

  Widget _accountEdit(BuildContext ctx, Account currentAccount) {
    final nav = BlocProvider.of<NavigationCubit>(ctx);
    final repository = di<
        EntitiesRepository<AccountEntity>>();
    final bloc = BlocProvider.of<AccountsBloc>(ctx);
    return EditAccountScreen(
        onSave: (context, entity) async {
          await repository.update(entity);
          await di<CurrentAccount>().setEntity(entity);
          BlocProvider.of<AccountsBloc>(ctx)
              .add(EntitiesUpdated<AccountEntity>([entity], persist: false));
          nav.goHome();
        },
        onDelete: (context, entity) async {
          final deleted = entity.copyWith(deleted: true);
          await repository.update(entity.copyWith(deleted: true));
          bloc.add(EntitiesUpdated<AccountEntity>([deleted], persist: false));
          nav.goHome();
        },
        entity: currentAccount);
  }

  Widget _verseBin(BuildContext ctx, Account account) =>
      BlocProvider<BinBloc<VerseEntity, Verse>>(
          create: (ctx) => BinBloc<VerseEntity, Verse>(
                initialState: BinLoadInProgress<VerseEntity>(),
                repository: RepositoryProvider.of<VersesRepository>(ctx),
                entitiesBloc: BlocProvider.of<VersesBloc>(ctx),
              )..add(BinLoaded<VerseEntity>(account: account)),
          child: const BinScreen<VerseEntity, Verse>(typeIcon: Icons.menu_book_rounded));
}
