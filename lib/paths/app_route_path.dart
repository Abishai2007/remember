import 'package:equatable/equatable.dart';


class InvalidPathException implements Exception {
  final String message;
  InvalidPathException(this.message);

  @override
  String toString() => 'InvalidPathException: $message';
}

abstract class AppRoutePath extends Equatable {
  static final String name = '';

  const AppRoutePath();
  
  @override
  List<Object?> get props => [];
  
  String get segment => '';
  String get path => '';

  @override
  String toString() => 'AppRoutePath';
}

abstract class ChildPath {
  AppRoutePath get parent;
}


