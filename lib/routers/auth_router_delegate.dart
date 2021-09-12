import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/navigation/navigation.dart';
import 'package:remem_me/routers/routers.dart';
import 'package:remem_me/screens/base_screen.dart';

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
    return BlocProvider.value(
        value: nav,
        child: Navigator(
          key: navigatorKey,
          pages: [
            MaterialPage(
              child: BaseScreen(nav),
            ),
          ],
          onPopPage: (route, result) {
            if (!route.didPop(result)) {
              return false;
            }
            notifyListeners();
            return true;
          },
        ));
  }

  @override
  Future<void> setNewRoutePath(AppRoutePath path) async {
    nav.go(path);
  }
}
