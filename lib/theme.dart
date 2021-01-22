import 'dart:ui';

import 'package:flutter/material.dart';




class RememMeTheme {

  static const Color appColor = Color(0xFFA30131);

  static final AppBarTheme appBarTheme = AppBarTheme(color: appColor);

  static final TextTheme thinTextTheme = TextTheme(
//    title: TextStyle(fontSize: 16.0, height: 1.2, fontWeight: FontWeight.w300),
    body1: TextStyle(height: 1.3, fontWeight: FontWeight.w300),
//    subhead: TextStyle(fontSize: 16.0, height: 1.2, fontWeight: FontWeight.w300),
//    caption: TextStyle(fontSize: 12.0, height: 1.2, fontWeight: FontWeight.w300),
    overline: TextStyle(fontWeight: FontWeight.w300, letterSpacing: 0.0),
  );

  static ThemeData light = ThemeData(
    brightness: Brightness.light,
    appBarTheme: appBarTheme,
    primaryColor: Colors.indigo,
    accentColor: Colors.orange,
    textTheme: thinTextTheme,
    backgroundColor: Colors.blueGrey[100]);

  static ThemeData dark = ThemeData(
    brightness: Brightness.dark,
    appBarTheme: appBarTheme,
    primaryColor: Colors.indigoAccent,
    accentColor: Colors.orangeAccent,
    textTheme: thinTextTheme,
  );
}
