import 'package:flutter_bloc/flutter_bloc.dart';

abstract class BlocUtil {
  static Future<T> firstOf<E, T>(Bloc<E, T> bloc, List<Type> states) {
      if (states.contains(bloc.state.runtimeType)) {
        return Future.value(bloc.state);
      } else {
        return bloc.stream
            .where((state) => states.contains(state.runtimeType))
            .first;
      }
  }
}