import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/accounts/accounts.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/navigation/navigation.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/routers/routers.dart';
import 'package:remem_me/screens/scores_screen.dart';
import 'package:remem_me/screens/screens.dart';
import 'package:repository_core/repository_core.dart';
import 'package:repository_hive/repository_hive.dart';

import 'fade_animation_page.dart';

class AppRouterDelegate extends RouterDelegate<AppRoutePath>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<AppRoutePath> {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  final NavigationCubit nav;

  /*AppState get appState => _appState;
  AppState _appState;

  set appState(AppState value) {
    if (value == _appState) {
      return;
    }
    _appState = value;
    notifyListeners();
  }*/


  AppRouterDelegate(this.nav);

  @override
  Widget build(BuildContext ctx) {
    return Navigator(
      key: navigatorKey,
      pages: [
        if (nav.state is HomePath) FadeAnimationPage( // todo: make sure fading works like with BottomNavigationBar from example
            child: HomeScreen(),
            key: ValueKey('ScoresScreen'),
          ) else if (nav.state is ScoresPath) FadeAnimationPage( // todo: make sure fading works like with BottomNavigationBar from example
            child: ScoresScreen(),
            key: ValueKey('ScoresScreen'),
          )
           else
          FadeAnimationPage(
            child: EditAccountScreen(onSave: (account) {}),
            key: ValueKey('AccountPage'),
          ),
      ],
      onPopPage: (route, result) {
        notifyListeners();
        return route.didPop(result);
      },
    );
  }

  @override
  Future<void> setNewRoutePath(AppRoutePath path) async {
    // This is not required for inner router delegate because it does not
    // parse route
    assert(false);
  }

  Widget _accountAdd(BuildContext ctx) =>
      EditAccountScreen(onSave: (account) async {
        await RepositoryProvider.of<AccountsRepository>(ctx).create(account);
        Settings().saveInt(Settings.CURRENT_ACCOUNT, account.id);
        BlocProvider.of<AccountsBloc>(ctx)
            .add(EntitiesAdded<Account>([account], persist: false));
        // appBeamer.currentState!.routerDelegate.beamBack();
      });
}
