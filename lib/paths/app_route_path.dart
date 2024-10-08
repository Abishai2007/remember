import 'package:equatable/equatable.dart';
import 'package:remem_me/app.dart';

import '../models/models.dart';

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


class ResetPasswordPath extends AppRoutePath {
  static const String name = 'reset-password';
  final String uidb64;
  final String token;

  ResetPasswordPath({required this.uidb64, required this.token}) : super();

  ResetPasswordPath.fromUri(Uri uri)
      : uidb64 = uri.queryParameters['uidb64']!,
        token = uri.queryParameters['token']!;

  static bool matches(Uri uri) =>
      uri.pathSegments.length == 1 &&
          uri.pathSegments[0] == name &&
          uri.queryParameters['uidb64'] != null &&
          uri.queryParameters['token'] != null;
}
