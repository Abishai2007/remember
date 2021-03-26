import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'utils/color.dart';

class RememMeTheme {
  static const Color appColor = Color(0xFFA30131);

  static final AppBarTheme appBarTheme = AppBarTheme(
    color: appColor,
    brightness: Brightness.dark,
  );

  static final TextTheme thinTextTheme = TextTheme(
    // title: TextStyle(fontSize: 16.0, height: 1.2, fontWeight: FontWeight.w300),
    bodyText2: TextStyle(fontWeight: FontWeight.w300),
    // subhead: TextStyle(fontSize: 16.0, height: 1.2, fontWeight: FontWeight.w300),
    // caption: TextStyle(fontSize: 12.0, height: 1.2, fontWeight: FontWeight.w300),
    overline: TextStyle(
        fontSize: 12.0, fontWeight: FontWeight.w300, letterSpacing: 0.0),
  );

  static ThemeData light = ThemeData(
      brightness: Brightness.light,
      appBarTheme: appBarTheme,
      primaryColor: FlatDark.indigo,
      accentColor: FlatDark.amber,
      textTheme: thinTextTheme,
      backgroundColor: Colors.blueGrey[100],
      selectedRowColor: Colors.blueGrey[50],
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(primary: Flat.indigo)
    )
  );

  static ThemeData dark = ThemeData(
    brightness: Brightness.dark,
    appBarTheme: appBarTheme,
    primaryColor: FlatDark.indigo,
    accentColor: FlatDark.amber,
    textTheme: thinTextTheme,
    backgroundColor: Colors.blueGrey[700],
    selectedRowColor: Colors.blueGrey[800],
    dialogBackgroundColor: Colors.blueGrey[800],
    scaffoldBackgroundColor: Colors.blueGrey[900],
  );
}
