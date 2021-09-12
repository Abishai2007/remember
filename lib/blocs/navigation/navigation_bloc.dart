

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/routers/routers.dart';


class NavigationCubit extends Cubit<AppRoutePath> {
  NavigationCubit() : super(HomePath());

  void goTo(AppRoutePath path) {
    emit(path);
  }
}


class AppState extends ChangeNotifier {
  int _selectedIndex;

  AppState() : _selectedIndex = 0;

  int get selectedIndex => _selectedIndex;

  set selectedIndex(int idx) {
    _selectedIndex = idx;
    notifyListeners();
  }

}
