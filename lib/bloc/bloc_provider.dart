import 'package:flutter/material.dart';
import 'package:remem_me/bloc/verse_bloc.dart';


class BlocProvider extends InheritedWidget {
  const BlocProvider({
    Key key,
    @required this.verseBloc,
    @required Widget child,
}) : super(key: key, child: child);

  final VerseBloc verseBloc;

  static BlocProvider of(BuildContext context) {
    return context.inheritFromWidgetOfExactType(BlocProvider);
  }

  @override
  bool updateShouldNotify(InheritedWidget oldWidget) {
    return false;
  }

}