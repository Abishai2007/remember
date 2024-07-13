import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTheme {
  static const AppBarTheme appBarTheme = AppBarTheme(
    backgroundColor: AppColor.dark,
    systemOverlayStyle: SystemUiOverlayStyle.light,
    titleSpacing: 0.0,
    centerTitle: true,
  );

  static final FloatingActionButtonThemeData fabTheme =
      FloatingActionButtonThemeData(backgroundColor: Colors.grey[700]);

  static const PageTransitionsTheme pageTransitionsTheme =
      PageTransitionsTheme(builders: {
    TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
    TargetPlatform.android: ZoomPageTransitionsBuilder(),
  });

  static const TextTheme appTextTheme = TextTheme(
    headlineMedium: TextStyle(),
    titleLarge: TextStyle(fontSize: 18.0, fontWeight: FontWeight.w500),
    // titleMedium: TextStyle(fontFamily: 'Sans'),
    titleSmall: TextStyle(fontSize: 18.0, height: 2.0),
    labelSmall: TextStyle(fontSize: 12.0, letterSpacing: 0.0),
  );

  static ThemeData light = ThemeData.from(
    useMaterial3: false,
    colorScheme: AppColorScheme.light,
    textTheme:
        appTextTheme.apply(displayColor: AppColor.dark, fontFamily: 'Sans'),
  ).copyWith(
    pageTransitionsTheme: pageTransitionsTheme,
    appBarTheme: appBarTheme,
    indicatorColor: Flat.amber,
    floatingActionButtonTheme: fabTheme,
    iconTheme: const IconThemeData(color: FlatDark.grey),
    drawerTheme: DrawerThemeData(backgroundColor: Colors.grey[50]),
    dialogBackgroundColor: Colors.grey[100],
    cardColor: Colors.white,
  );

  static ThemeData dark = ThemeData.from(
    useMaterial3: false,
    colorScheme: AppColorScheme.dark,
    textTheme:
        appTextTheme.apply(displayColor: AppColor.light, fontFamily: 'Sans'),
  ).copyWith(
    pageTransitionsTheme: pageTransitionsTheme,
    appBarTheme: appBarTheme,
    indicatorColor: Flat.amber,
    floatingActionButtonTheme: fabTheme,
    iconTheme: const IconThemeData(color: Flat.grey),
    drawerTheme: DrawerThemeData(backgroundColor: Colors.grey[900]),
    dialogBackgroundColor: Colors.grey[850],
    cardColor: FlatDark.tar,
    checkboxTheme: CheckboxThemeData(
      fillColor: _darkSelectedColor(),
    ),
    radioTheme: RadioThemeData(
      fillColor: _darkSelectedColor(),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: _darkSelectedColor(),
      trackColor: _darkSelectedColor(),
    ),
  );

  static WidgetStateProperty<Color?> _darkSelectedColor() {
    return WidgetStateProperty.resolveWith<Color?>(
        (Set<WidgetState> states) {
      if (states.contains(WidgetState.disabled)) {
        return null;
      }
      if (states.contains(WidgetState.selected)) {
        return AppColor.light;
      }
      return null;
    });
  }

  static ThemeData appBar = ThemeData.from(
    useMaterial3: false,
    colorScheme: AppColorScheme.appBar,
    textTheme: appTextTheme.apply(fontFamily: 'Sans'),
  ).copyWith(
    appBarTheme: appBarTheme,
    indicatorColor: Flat.amber,
    textSelectionTheme: const TextSelectionThemeData(cursorColor: Flat.amber),
  );
}
