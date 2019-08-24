import 'package:flutter/material.dart';
import 'package:remem_me/ui/overview_page.dart';

void main() => runApp(RememMeApp());

class RememMeApp extends StatelessWidget {
  static const Color appColor = Color(0xFFA30131);

  @override
  Widget build(BuildContext ctx) {
    AppBarTheme appBarTheme = AppBarTheme(color: appColor);
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Reactive Flutter',
        theme: ThemeData(
            brightness: Brightness.light,
            appBarTheme: appBarTheme,
            primaryColor: Colors.indigo,
            accentColor: Colors.orange
        ),
        darkTheme: ThemeData(
            brightness: Brightness.dark,
            appBarTheme: appBarTheme,
            primaryColor: Colors.indigo,
            accentColor: Colors.orange,
        ),
        home: OverviewPage());
  }
}
