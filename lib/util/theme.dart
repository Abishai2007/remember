import 'dart:ui';

import 'package:flutter/material.dart';




class RememMeTheme {

  static const Color appColor = Color(0xFFA30131);

  static final AppBarTheme appBarTheme = AppBarTheme(color: appColor);

  static final TextTheme thinTextTheme = TextTheme(
    title: TextStyle(fontSize: 16.0, height: 1.2, fontWeight: FontWeight.w300),
    body1: TextStyle(fontSize: 16.0, height: 1.2, fontWeight: FontWeight.w300),
  );

  static final ThemeData light = ThemeData(
    brightness: Brightness.light,
    appBarTheme: appBarTheme,
    primaryColor: Colors.indigo,
    accentColor: Colors.orange,
    textTheme: thinTextTheme
  );

  static final ThemeData dark = ThemeData(
    brightness: Brightness.dark,
    appBarTheme: appBarTheme,
    primaryColor: Colors.indigoAccent,
    accentColor: Colors.orangeAccent,
    textTheme: thinTextTheme
  );
}
