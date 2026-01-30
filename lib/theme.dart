import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Provides the user's theme mode preference to the widget tree.
/// Place inside a listener that rebuilds when settings change.
class ThemeModeProvider extends InheritedWidget {
  final ThemeMode themeMode;

  const ThemeModeProvider({
    super.key,
    required this.themeMode,
    required super.child,
  });

  static ThemeMode of(BuildContext context) {
    final provider =
        context.dependOnInheritedWidgetOfExactType<ThemeModeProvider>();
    return provider?.themeMode ?? ThemeMode.system;
  }

  @override
  bool updateShouldNotify(ThemeModeProvider oldWidget) =>
      themeMode != oldWidget.themeMode;
}

class AppTheme {
  /// Returns the appropriate theme based on app settings and system brightness.
  /// Use this for dialogs that need to respect the app's theme setting.
  static ThemeData current(BuildContext context) {
    final themeMode = ThemeModeProvider.of(context);
    final isLight = themeMode == ThemeMode.system
        ? MediaQuery.of(context).platformBrightness == Brightness.light
        : themeMode == ThemeMode.light;
    return isLight ? light : dark;
  }
  static ThemeData light = ThemeData.from(
          useMaterial3: true,
          colorScheme: AppColorScheme.light,
          textTheme: textLight)
      .copyWith(
    pageTransitionsTheme: pageTransitions,
    appBarTheme: appBar,
    iconTheme: IconThemeData(color: AppColorScheme.light.outline),
    listTileTheme: listTileLight,
    drawerTheme: drawer,
    floatingActionButtonTheme: fab,
    dialogTheme: dialogLight,
    cardTheme: CardThemeData(color: AppColorScheme.light.surfaceContainerLowest),
    inputDecorationTheme: inputDecorationLight,
    scrollbarTheme: scrollBar,
  );
  static ThemeData dark = ThemeData.from(
          useMaterial3: true,
          colorScheme: AppColorScheme.dark,
          textTheme: textDark)
      .copyWith(
    pageTransitionsTheme: pageTransitions,
    appBarTheme: appBar,
    iconTheme: IconThemeData(color: AppColorScheme.dark.outline),
    listTileTheme: listTileDark,
    drawerTheme: drawer,
    floatingActionButtonTheme: fab,
    dialogTheme: dialogDark,
    cardTheme: CardThemeData(color: AppColorScheme.dark.surfaceContainerLowest),
    inputDecorationTheme: inputDecorationDark,
    scrollbarTheme: scrollBar,
  );

  static ThemeData twilight = AppTheme.dark.copyWith(
      iconTheme: appBar.iconTheme,
      tabBarTheme: tabBarTheme,
      textSelectionTheme: TextSelectionThemeData(
          cursorColor: AppTheme.dark.colorScheme.secondary),
      inputDecorationTheme: inputDecorationTwilight);

  static AppBarTheme appBar = const AppBarTheme(
      elevation: 4.0,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.black,
      foregroundColor: Colors.white,
      backgroundColor: AppColor.dark,
      iconTheme: IconThemeData(color: Colors.white),
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleTextStyle: TextStyle(fontSize: 18.0, color: Colors.white),
      titleSpacing: 0.0,
      centerTitle: false);

  static const tabBarTheme = TabBarThemeData(
      dividerHeight: 0.0,
      indicatorColor: Flat.amber,
      unselectedLabelColor: Colors.white70);

  static final listTileLight = ListTileThemeData(
    iconColor: AppColorScheme.light.outline,
    tileColor: Colors.transparent,
    //AppColorScheme.light.surfaceContainerLowest,
    selectedTileColor: AppColorScheme.light.surfaceContainerHigh,
  );

  static final listTileDark = ListTileThemeData(
    iconColor: AppColorScheme.dark.outline,
    tileColor: Colors.transparent,
    selectedTileColor: AppColorScheme.dark.surfaceContainerHigh,
  );

  static final FloatingActionButtonThemeData fab =
      FloatingActionButtonThemeData(
          foregroundColor: Colors.white,
          backgroundColor: AppColorScheme.dark.outlineVariant,
          shape: const CircleBorder());

  static final filledIconButtonStyle = IconButton.styleFrom(
    backgroundColor: AppColor.dark,
    foregroundColor: Colors.white,
  );

  static const PageTransitionsTheme pageTransitions =
      PageTransitionsTheme(builders: {
    TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
    TargetPlatform.android: ZoomPageTransitionsBuilder()
  });

  static const drawer = DrawerThemeData(shape: Border(), endShape: Border());

  static final scrollBar = ScrollbarThemeData(
    thumbVisibility: WidgetStateProperty.all<bool>(true),
    radius: const Radius.circular(8),
  );

  static final dialogLight = DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
      shadowColor: AppColorScheme.light.outline,
      backgroundColor: AppColorScheme.light.surfaceContainerLow,
      titleTextStyle: TextStyle(
        fontSize: 20.0,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.15,
        fontFamily: FontType.Sans.name,
        color: AppColorScheme.light.onSurface,
      ));

  static final dialogDark = DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
      shadowColor: AppColorScheme.dark.surface,
      backgroundColor: AppColorScheme.dark.surfaceContainerLow,
      titleTextStyle: TextStyle(
        fontSize: 20.0,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.15,
        fontFamily: FontType.Sans.name,
        color: AppColorScheme.dark.onSurface,
      ));

  static final inputDecorationLight = InputDecorationTheme(
    isDense: true,
    filled: true,
    fillColor: AppColorScheme.light.surfaceContainer,
    // default: ColorScheme.surfaceContainerHighest
    prefixIconColor: AppColorScheme.light.outline,
    suffixIconColor: AppColorScheme.light.outline,
    border: underlineInputBorder,
  );

  static final inputDecorationDark = InputDecorationTheme(
    isDense: true,
    filled: true,
    // fillColor default: ColorScheme.surfaceContainerHighest
    prefixIconColor: AppColorScheme.dark.outline,
    suffixIconColor: AppColorScheme.dark.outline,
    border: underlineInputBorder,
  );

  static const inputDecorationTwilight = InputDecorationTheme(
    hintStyle: TextStyle(color: Colors.white70),
    fillColor: Colors.transparent,
    border: underlineInputBorder,
  );

  static const underlineInputBorder = UnderlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(4)),
    borderSide: BorderSide.none,
  );

  /// Font fallback chain using system fonts for comprehensive 46-language support
  /// Covers: Latin/Cyrillic/Greek (31 langs), Hebrew (1), Arabic (2), CJK (4),
  ///         Thai (1), Myanmar (1), Ethiopic (2), Tamil (1), Telugu (1), Malayalam (1)
  /// Strategy: Bundle only Latin/Cyrillic/Greek/Hebrew/Arabic, use system fonts for others
  /// Platform-specific fonts ensure fallback works even if Noto fonts unavailable
  static const sansFallback = [
    // CJK - System fonts (ja, ko, zh_Hans, zh_Hant)
    // Android has Noto Sans CJK; iOS/macOS use PingFang/Hiragino; Windows uses YaHei/Gothic
    'Noto Sans CJK JP', 'Hiragino Sans', 'Yu Gothic',           // Japanese
    'Noto Sans CJK KR', 'Apple SD Gothic Neo', 'Malgun Gothic', // Korean
    'Noto Sans CJK SC', 'PingFang SC', 'Microsoft YaHei',       // Simplified Chinese
    'Noto Sans CJK TC', 'PingFang TC', 'Microsoft JhengHei',    // Traditional Chinese
    // Thai, Myanmar, Ethiopic, Indic - System fonts
    'Noto Sans Thai', 'Thonburi', 'Leelawadee UI',              // Thai (th)
    'Noto Sans Myanmar', 'Myanmar Text',                        // Myanmar (my)
    'Noto Sans Ethiopic', 'Kefa', 'Nyala',                      // Ethiopic (am, ti)
    'Noto Sans Tamil', 'Tamil MN',                              // Tamil (ta)
    'Noto Sans Telugu', 'Nirmala UI',                           // Telugu (te)
    'Noto Sans Malayalam', 'Malayalam Sangam MN',               // Malayalam (ml)
    // Arabic - Bundled (ar, ur)
    'NotoSansArabic',
  ];

  static const serifFallback = [
    // CJK Serif - System fonts (ja, ko, zh_Hans, zh_Hant)
    'Noto Serif CJK JP', 'Hiragino Mincho ProN', 'Yu Mincho',   // Japanese
    'Noto Serif CJK KR', 'AppleMyungjo', 'Batang',              // Korean
    'Noto Serif CJK SC', 'Songti SC', 'SimSun',                 // Simplified Chinese
    'Noto Serif CJK TC', 'Songti TC', 'PMingLiU',               // Traditional Chinese
    // Ethiopic Serif - System fonts (am, ti)
    'Noto Serif Ethiopic', 'Kefa',
    // Hebrew - Bundled (he)
    'SerifHebrew',
  ];

  static const monoFallback = [
    // CJK Monospace - System fonts (ja, ko, zh_Hans, zh_Hant)
    'Noto Sans Mono CJK JP', 'Osaka-Mono', 'MS Gothic',         // Japanese
    'Noto Sans Mono CJK KR', 'AppleGothic', 'Gulim',            // Korean
    'Noto Sans Mono CJK SC', 'Menlo', 'Consolas',               // Simplified Chinese
    'Noto Sans Mono CJK TC', 'Courier New',                     // Traditional Chinese
    // Thai, Myanmar, Ethiopic, Indic - System monospace fallbacks
    'Courier New', 'Monaco', 'Menlo', 'Consolas',               // Generic monospace
    // Arabic - Bundled (ar, ur)
    'NotoSansArabic',
  ];

  /// Applies font family fallback to all text styles in a TextTheme
  static TextTheme _applyFallbackFonts(TextTheme theme, List<String> fallback) {
    return TextTheme(
      displayLarge: theme.displayLarge?.copyWith(fontFamilyFallback: fallback),
      displayMedium: theme.displayMedium?.copyWith(fontFamilyFallback: fallback),
      displaySmall: theme.displaySmall?.copyWith(fontFamilyFallback: fallback),
      headlineLarge: theme.headlineLarge?.copyWith(fontFamilyFallback: fallback),
      headlineMedium: theme.headlineMedium?.copyWith(fontFamilyFallback: fallback),
      headlineSmall: theme.headlineSmall?.copyWith(fontFamilyFallback: fallback),
      titleLarge: theme.titleLarge?.copyWith(fontFamilyFallback: fallback),
      titleMedium: theme.titleMedium?.copyWith(fontFamilyFallback: fallback),
      titleSmall: theme.titleSmall?.copyWith(fontFamilyFallback: fallback),
      bodyLarge: theme.bodyLarge?.copyWith(fontFamilyFallback: fallback),
      bodyMedium: theme.bodyMedium?.copyWith(fontFamilyFallback: fallback),
      bodySmall: theme.bodySmall?.copyWith(fontFamilyFallback: fallback),
      labelLarge: theme.labelLarge?.copyWith(fontFamilyFallback: fallback),
      labelMedium: theme.labelMedium?.copyWith(fontFamilyFallback: fallback),
      labelSmall: theme.labelSmall?.copyWith(fontFamilyFallback: fallback),
    );
  }

  /// Returns the appropriate fallback font list for the given font family
  static List<String> fallbackFor(String fontFamily) {
    if (fontFamily == FontType.Serif.name || fontFamily == 'SerifHebrew') return serifFallback;
    if (fontFamily == FontType.Mono.name) return monoFallback;
    return sansFallback;
  }

  static final textLight = _applyFallbackFonts(
    Typography.blackMountainView.apply(fontFamily: FontType.Sans.name),
    sansFallback,
  );

  static final textDark = _applyFallbackFonts(
    Typography.whiteMountainView.apply(fontFamily: FontType.Sans.name),
    sansFallback,
  );
}
