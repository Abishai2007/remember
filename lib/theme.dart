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
    floatingActionButtonTheme: fabTheme,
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
          iconTheme: IconThemeData(color: AppColorScheme.dark.outline),
          iconButtonTheme: IconButtonThemeData(
            style: ButtonStyle(
              iconColor: WidgetStateProperty.all(Colors.white70),
            ),
          ),
          drawerTheme:
              const DrawerThemeData(shape: Border(), endShape: Border()),
          indicatorColor: Flat.amber,
          floatingActionButtonTheme: fabTheme,
          cardColor: Colors.black);

  static AppBarTheme appBarTheme = const AppBarTheme(
    foregroundColor: Colors.white,
    backgroundColor: AppColor.dark,
    systemOverlayStyle: SystemUiOverlayStyle.light,
    titleTextStyle: TextStyle(fontSize: 16.0, color: Colors.white),
    titleSpacing: 0.0,
    centerTitle: true,
  );

  static final FloatingActionButtonThemeData fabTheme =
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

  static const textThemeLight = Typography.blackMountainView;

  static const textThemeDark = Typography.whiteMountainView;
}
