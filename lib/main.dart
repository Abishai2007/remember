import 'package:flutter/material.dart';
import 'package:remem_me/ui/overview_page.dart';

void main() => runApp(RememMeApp());

class RememMeApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    AppBarTheme appBarTheme = AppBarTheme(color: Color(0xFFA30131));
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Reactive Flutter',
        theme: ThemeData(
            brightness: Brightness.light,
            appBarTheme: appBarTheme,
            primaryColor: Colors.red,
            accentColor: Colors.orange
        ),
        darkTheme: ThemeData(
            brightness: Brightness.dark,
            appBarTheme: appBarTheme,
            primaryColor: Colors.red,
            accentColor: Colors.orange,
        ),
        home: OverviewPage());
  }
}
