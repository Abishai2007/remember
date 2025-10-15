import 'package:flutter/material.dart';

class Flat {
  static const List<Color> wheel = [
    indigo,
    purple,
    pink,
    red,
    scarlet,
    orange,
    amber,
    chartreuse,
    green,
    spring,
    cyan,
    azure,
    blue
  ];

  static const Color indigo = Color(0xFF6778c8);
  static const Color purple = Color(0xFF9B59B6);
  static const Color pink = Color(0xFFc15279);
  static const Color red = Color(0xFFE74C3C);
  static const Color scarlet = Color(0xFFe6652f);
  static const Color orange = Color(0xFFE67E22);
  static const Color amber = Color(0xFFeba118);
  static const Color chartreuse = Color(0xFF8fc840);
  static const Color green = Color(0xFF2ECC71);
  static const Color spring = Color(0xFF24c486);
  static const Color cyan = Color(0xFF1ABC9C);
  static const Color azure = Color(0xFF27aabb);
  static const Color blue = Color(0xFF3498DB);
  static const Color silver = Color(0xFFECF0F1);
  static const Color grey = Color(0xFF95A5A6);
  static const Color asphalt = Color(0xFF34495E);
}

class FlatDark {
  static const List<Color> wheel = [
    indigo,
    purple,
    pink,
    red,
    scarlet,
    orange,
    amber,
    chartreuse,
    green,
    spring,
    cyan,
    azure,
    blue
  ];

  static const Color indigo = Color(0xFF5b62b3);
  static const Color purple = Color(0xFF8E44AD);
  static const Color pink = Color(0xFFa73e6c);
  static const Color red = Color(0xFFC0392B);
  static const Color scarlet = Color(0xFFc94615);
  static const Color orange = Color(0xFFD35400);
  static const Color amber = Color(0xFFe37809);
  static const Color chartreuse = Color(0xFF8da539);
  static const Color green = Color(0xFF27AE60);
  static const Color spring = Color(0xFF1ea772);
  static const Color cyan = Color(0xFF16A085);
  static const Color azure = Color(0xFF1f909f);
  static const Color blue = Color(0xFF2980B9);
  static const Color silver = Color(0xFFBDC3C7);
  static const Color grey = Color(0xFF7F8C8D);
  static const Color asphalt = Color(0xFF2C3E50);
  static const Color tar = Color(0xFF151515);
}

class AppColor {
  static const Color dark = Color(0xFFA30131);
  static const Color base = Color(0xFFCA0039);
  static const Color light = Color(0xFFFF6666);
}

class AppColorScheme {
  // Generate tonal palettes for container colors (light theme)
  static late final _lightPrimaryPalette = ColorScheme.fromSeed(
    seedColor: AppColor.dark,
    brightness: Brightness.light,
  );

  static late final _lightSecondaryPalette = ColorScheme.fromSeed(
    seedColor: FlatDark.amber,
    brightness: Brightness.light,
  );

  static late final _lightTertiaryPalette = ColorScheme.fromSeed(
    seedColor: FlatDark.indigo,
    brightness: Brightness.light,
  );

  // Generate tonal palettes for container colors (dark theme)
  static late final _darkPrimaryPalette = ColorScheme.fromSeed(
    seedColor: AppColor.light,
    brightness: Brightness.dark,
  );

  static late final _darkSecondaryPalette = ColorScheme.fromSeed(
    seedColor: Flat.amber,
    brightness: Brightness.dark,
  );

  static late final _darkTertiaryPalette = ColorScheme.fromSeed(
    seedColor: Flat.blue,
    brightness: Brightness.dark,
  );

  static final light = ColorScheme.fromSeed(
    seedColor: FlatDark.grey,
    dynamicSchemeVariant: DynamicSchemeVariant.neutral,
    brightness: Brightness.light,
    primary: AppColor.dark,
    primaryFixed: AppColor.dark,
    primaryContainer: _lightPrimaryPalette.primaryContainer,
    onPrimaryContainer: _lightPrimaryPalette.onPrimaryContainer,
    secondary: FlatDark.amber,
    secondaryFixed: Flat.amber,
    secondaryContainer: _lightSecondaryPalette.primaryContainer,
    onSecondaryContainer: _lightSecondaryPalette.onPrimaryContainer,
    tertiary: FlatDark.indigo,
    tertiaryFixed: Flat.indigo,
    tertiaryContainer: _lightTertiaryPalette.primaryContainer,
    onTertiaryContainer: _lightTertiaryPalette.onPrimaryContainer,
    error: FlatDark.indigo,
  );

  static final dark = ColorScheme.fromSeed(
    seedColor: Flat.grey,
    dynamicSchemeVariant: DynamicSchemeVariant.neutral,
    brightness: Brightness.dark,
    primary: AppColor.light,
    primaryFixed: AppColor.dark,
    primaryContainer: _darkPrimaryPalette.primaryContainer,
    onPrimaryContainer: _darkPrimaryPalette.onPrimaryContainer,
    secondary: Flat.amber,
    secondaryFixed: FlatDark.amber,
    secondaryContainer: _darkSecondaryPalette.primaryContainer,
    onSecondaryContainer: _darkSecondaryPalette.onPrimaryContainer,
    tertiary: Flat.blue,
    tertiaryFixed: FlatDark.blue,
    tertiaryContainer: _darkTertiaryPalette.primaryContainer,
    onTertiaryContainer: _darkTertiaryPalette.onPrimaryContainer,
    error: Flat.blue,
  );
}