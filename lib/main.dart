import 'package:flutter/material.dart';
import 'package:remem_me/bloc/overview_bloc.dart';
import 'package:remem_me/ui/overview_page.dart';

import 'bloc/bloc_provider.dart';

void main() => runApp(RememMeApp());

class RememMeApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    AppBarTheme appBarTheme = AppBarTheme(color: Colors.red[900]);
    return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Reactive Flutter',
          theme: ThemeData(
            brightness: Brightness.light,
            primaryColor: Colors.red,
            appBarTheme: appBarTheme
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            appBarTheme: appBarTheme
          ),
          home: BlocProvider(
            bloc: OverviewBloc(),
            child: OverviewPage(title: 'My Verse List')
          )
        );
  }
}
