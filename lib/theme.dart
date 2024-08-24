import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTheme {
  static ThemeData light = ThemeData.from(
          useMaterial3: true,
          colorScheme: AppColorScheme.light,
          textTheme: textLight)
      .copyWith(
    highlightColor: AppColorScheme.light.surfaceContainerHigh,
    pageTransitionsTheme: pageTransitions,
    appBarTheme: appBar,
    tabBarTheme: tabBar,
    iconTheme: IconThemeData(color: AppColorScheme.light.outline),
    listTileTheme: listTileLight,
    drawerTheme: drawer,
    floatingActionButtonTheme: fab,
    dialogTheme: dialogLight,
    cardTheme: CardTheme(color: AppColorScheme.light.surfaceContainerLowest),
  );

  static ThemeData dark = ThemeData.from(
          useMaterial3: true,
          colorScheme: AppColorScheme.dark,
          textTheme: textDark)
      .copyWith(
    highlightColor: AppColorScheme.dark.surfaceContainerHigh,
    pageTransitionsTheme: pageTransitions,
    appBarTheme: appBar,
    tabBarTheme: tabBar,
    iconTheme: IconThemeData(color: AppColorScheme.dark.outline),
    listTileTheme: listTileDark,
    drawerTheme: drawer,
    floatingActionButtonTheme: fab,
    dialogTheme: dialogDark,
    cardTheme: CardTheme(color: AppColorScheme.dark.surfaceContainerLowest),
  );

  static AppBarTheme appBar = const AppBarTheme(
      foregroundColor: Colors.white,
      backgroundColor: AppColor.dark,
      iconTheme: IconThemeData(color: Colors.white),
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleTextStyle: TextStyle(fontSize: 18.0, color: Colors.white),
      titleSpacing: 0.0,
      centerTitle: true);

  static const tabBar = TabBarTheme(
      dividerHeight: 0.0,
      indicatorColor: Flat.amber,
      unselectedLabelColor: Colors.white70);

  static final iconButton = IconButtonThemeData(
      style: ButtonStyle(iconColor: WidgetStateProperty.all(Colors.yellow)));
  static final listTileLight = ListTileThemeData(
    iconColor: AppColorScheme.light.outline,
    tileColor: Colors.transparent, //AppColorScheme.light.surfaceContainerLowest,
    selectedTileColor: AppColorScheme.light.surfaceContainerHigh,
  );

  static final listTileDark = ListTileThemeData(
    iconColor: AppColorScheme.dark.outline,
    tileColor: AppColorScheme.dark.surfaceContainerLowest,
    selectedTileColor: AppColorScheme.dark.surfaceContainerHigh,
  );

  static final FloatingActionButtonThemeData fab =
      FloatingActionButtonThemeData(
          foregroundColor: Colors.white,
          backgroundColor: AppColorScheme.dark.outlineVariant,
          shape: const CircleBorder());

  static const PageTransitionsTheme pageTransitions =
      PageTransitionsTheme(builders: {
    TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
    TargetPlatform.android: ZoomPageTransitionsBuilder()
  });

  static const drawer = DrawerThemeData(shape: Border(), endShape: Border());

  static final dialogLight = DialogTheme(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
      shadowColor: AppColorScheme.light.outline,
      backgroundColor: AppColorScheme.light.surfaceContainer);

  static final dialogDark = DialogTheme(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
      shadowColor: AppColorScheme.dark.surface,
      backgroundColor: AppColorScheme.dark.surfaceContainer);

  static final textLight =
      Typography.blackMountainView.apply(fontFamily: 'Sans');

  static final textDark =
      Typography.whiteMountainView.apply(fontFamily: 'Sans');
}
