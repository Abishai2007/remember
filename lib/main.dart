import 'package:flutter/material.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/verse_bloc.dart';
import 'package:remem_me/ui/home_page.dart';

void main() => runApp(RememMeApp());

class RememMeApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    AppBarTheme appBarTheme = AppBarTheme(color: Colors.red[900]);
    return BlocProvider(
        verseBloc: VerseBloc(),
        child: MaterialApp(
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
          home: HomePage(title: 'My Verse List'),
        ));
  }
}
