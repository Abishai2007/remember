import 'package:flutter/material.dart';
import 'package:remem_me/ui/overview_page.dart';

import 'bloc/bloc_provider.dart';
import 'bloc/overview_bloc.dart';

void main() => runApp(RememMeApp());

class RememMeApp extends StatelessWidget {
  static const Color appColor = Color(0xFFA30131);

//  Widget build(BuildContext ctx) {
//    return BlocProvider(
//        bloc: OverviewBloc(), child: _OverviewScreen(title: 'My Verse List'));
//  }

  @override
  Widget build(BuildContext ctx) {
    AppBarTheme appBarTheme = AppBarTheme(color: appColor);
    return BlocProvider(
        bloc: OverviewBloc(),
        child: MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Reactive Flutter',
            theme: ThemeData(
                brightness: Brightness.light,
                appBarTheme: appBarTheme,
                primaryColor: Colors.indigo,
                accentColor: Colors.orange),
            darkTheme: ThemeData(
              brightness: Brightness.dark,
              appBarTheme: appBarTheme,
              primaryColor: Colors.indigo,
              accentColor: Colors.orange,
            ),
            home: OverviewPage()));
  }
}
