import 'package:flutter/material.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/verse_bloc.dart';
import 'package:remem_me/ui/home_page.dart';

void main() => runApp(RememMeApp());

class RememMeApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
        verseBloc: VerseBloc(),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Reactive Flutter',
          theme: ThemeData(
              primarySwatch: Colors.indigo, canvasColor: Colors.transparent),
          //Our only screen/page we have
          home: HomePage(title: 'My Verse List'),
        ));
  }
}
