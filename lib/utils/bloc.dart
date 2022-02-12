import 'package:flutter_bloc/flutter_bloc.dart';

abstract class BlocUtil {
  static Future<T> first<T>(Bloc bloc) {
      Future<T> result;
      if (bloc.state is T) {
        result = Future<T>.value(bloc.state);
      } else {
        result = bloc.stream
            .where((state) => state is T)
            .map((state) => state as T)
            .first;
      }
      return result;
  }
}