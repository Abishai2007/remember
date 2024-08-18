import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTheme {
  static ThemeData light = ThemeData.from(
          useMaterial3: true,
          colorScheme: AppColorScheme.light,
          textTheme: textTheme)
      .copyWith(
    //listTileTheme: ListTileThemeData(iconColor: textTheme.bodyLarge?.color),
    //dividerTheme: DividerThemeData(color: Colors.grey[300]),
    pageTransitionsTheme: pageTransitionsTheme,
    appBarTheme: appBarTheme,
    iconTheme: IconThemeData(color: AppColorScheme.light.outline),
    drawerTheme: const DrawerThemeData(shape: Border(), endShape: Border()),
    indicatorColor: Flat.amber,
    floatingActionButtonTheme: fabTheme,
    dialogTheme: DialogTheme(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
        shadowColor: AppColorScheme.light.outline,
        backgroundColor: AppColorScheme.light.surfaceContainer),
    //dialogBackgroundColor: Colors.grey[100],
    cardColor: AppColorScheme.light.surfaceContainerLowest,
  );

  static ThemeData dark = ThemeData.from(
          useMaterial3: true,
          colorScheme: AppColorScheme.dark,
          textTheme: textTheme)
      .copyWith(
          pageTransitionsTheme: pageTransitionsTheme,
          appBarTheme: appBarTheme,
          iconTheme: IconThemeData(color: Colors.white70),
          iconButtonTheme: IconButtonThemeData(
            style: ButtonStyle(
              iconColor: WidgetStateProperty.all(Colors.white),
            ),
          ),
          drawerTheme:
              const DrawerThemeData(shape: Border(), endShape: Border()),
          indicatorColor: Flat.amber,
          floatingActionButtonTheme: fabTheme,
          cardColor: Colors.black);

  /*static ThemeData dark = ThemeData.from(
          useMaterial3: true,
          colorScheme: AppColorScheme.dark,
          textTheme: Typography.blackMountainView
              .apply(
                  displayColor: AppColor.dark,
                  bodyColor: Colors.black54,
                  fontFamily: 'Sans')
              .copyWith(labelSmall: TextStyle(letterSpacing: 0.0)))
      .copyWith(
    tabBarTheme: TabBarTheme(indicatorColor: Flat.amber),
    dividerTheme: DividerThemeData(color: Colors.black.withOpacity(0.12)),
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
  );*/

  static WidgetStateProperty<Color?> _darkSelectedColor() {
    return WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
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
    useMaterial3: true,
    colorScheme: AppColorScheme.appBar,
    textTheme: appTextTheme.apply(fontFamily: 'Sans'),
  ).copyWith(
    appBarTheme: appBarTheme,
    tabBarTheme: const TabBarTheme(
      dividerHeight: 0.0,
      indicatorColor: Flat.amber,
      unselectedLabelColor: Colors.white70,
    ),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: Flat.amber),
  );

  static AppBarTheme appBarTheme = AppBarTheme(
    foregroundColor: Colors.white,
    backgroundColor: AppColor.dark,
    systemOverlayStyle: SystemUiOverlayStyle.light,
    titleTextStyle: textTheme.titleSmall,
    titleSpacing: 0.0,
    centerTitle: true,
  );

  static final FloatingActionButtonThemeData fabTheme =
      FloatingActionButtonThemeData(
    foregroundColor: Colors.white,
    backgroundColor: AppColorScheme.light.outline,
    shape: const CircleBorder(),
  );

  static const PageTransitionsTheme pageTransitionsTheme =
      PageTransitionsTheme(builders: {
    TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
    TargetPlatform.android: ZoomPageTransitionsBuilder(),
  });

  static final textTheme = TextTheme()
      .apply(
          displayColor: Colors.black54,
          bodyColor: Colors.black87,
          fontFamily: 'Sans')
      .copyWith(labelSmall: const TextStyle(letterSpacing: 0.0));

  static const TextTheme appTextTheme = TextTheme(
    headlineMedium: TextStyle(),
    titleLarge: TextStyle(fontSize: 18.0, fontWeight: FontWeight.w500),
    // titleMedium: TextStyle(fontFamily: 'Sans'),
    titleSmall: TextStyle(fontSize: 18.0, height: 2.0),
    labelSmall: TextStyle(fontSize: 12.0, letterSpacing: 0.0),
  );
}
