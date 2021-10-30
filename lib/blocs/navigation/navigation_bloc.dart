

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/routers/routers.dart';


class NavigationCubit extends Cubit<AppRoutePath> {
  NavigationCubit() : super(HomePath());

  void go(AppRoutePath path) {
    emit(path);
  }
}