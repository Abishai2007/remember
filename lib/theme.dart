import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTheme {
  static ThemeData light = ThemeData.from(
          useMaterial3: true,
          colorScheme: AppColorScheme.light,
          textTheme: textThemeLight)
      .copyWith(
    pageTransitionsTheme: pageTransitionsTheme,
    appBarTheme: appBarTheme,
    iconTheme: IconThemeData(color: AppColorScheme.light.outline),
    drawerTheme: const DrawerThemeData(shape: Border(), endShape: Border()),
    floatingActionButtonTheme: fabThemeLight,
    dialogTheme: DialogTheme(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
        shadowColor: AppColorScheme.light.outline,
        backgroundColor: AppColorScheme.light.surfaceContainer),
    cardColor: AppColorScheme.light.surfaceContainerLowest,
  );

  static ThemeData dark = ThemeData.from(
          useMaterial3: true,
          colorScheme: AppColorScheme.dark,
          textTheme: textThemeDark)
      .copyWith(
          pageTransitionsTheme: pageTransitionsTheme,
          appBarTheme: appBarTheme,
          tabBarTheme: const TabBarTheme(indicatorColor: Flat.amber),
          iconButtonTheme: IconButtonThemeData(
            style: ButtonStyle(
              iconColor: WidgetStateProperty.all(Colors.white),
            ),
          ),
          drawerTheme:
              const DrawerThemeData(shape: Border(), endShape: Border()),
          indicatorColor: Flat.amber,
          floatingActionButtonTheme: fabThemeDark,
          cardColor: Colors.black);

  static AppBarTheme appBarTheme = const AppBarTheme(
    foregroundColor: Colors.white,
    backgroundColor: AppColor.dark,
    systemOverlayStyle: SystemUiOverlayStyle.light,
    titleTextStyle: TextStyle(fontSize: 16.0),
    titleSpacing: 0.0,
    centerTitle: true,
  );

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

  static final FloatingActionButtonThemeData fabThemeLight =
      FloatingActionButtonThemeData(
    foregroundColor: Colors.white,
    backgroundColor: AppColorScheme.dark.outlineVariant,
    shape: const CircleBorder(),
  );

  static final FloatingActionButtonThemeData fabThemeDark =
      FloatingActionButtonThemeData(
    foregroundColor: Colors.white,
    backgroundColor: AppColorScheme.dark.outlineVariant,
    shape: const CircleBorder(),
  );

  static const PageTransitionsTheme pageTransitionsTheme =
      PageTransitionsTheme(builders: {
    TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
    TargetPlatform.android: ZoomPageTransitionsBuilder(),
  });

  static final textThemeLight = Typography.blackMountainView
      .apply(
          displayColor: AppColor.dark,
          //bodyColor: Colors.black87,
          fontFamily: 'Sans')
      .copyWith(labelSmall: const TextStyle(letterSpacing: 0.0));

  static final textThemeDark = Typography.whiteMountainView
      .apply(
          displayColor: AppColor.light,
          //bodyColor: Colors.black87,
          fontFamily: 'Sans')
      .copyWith(labelSmall: const TextStyle(letterSpacing: 0.0));
}
