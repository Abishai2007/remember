import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:remem_me/ui/overview_page.dart';

import 'bloc/bloc_provider.dart';
import 'bloc/overview_bloc.dart';
import 'bloc/preference_bloc.dart';
import 'l10n.dart';

void main() => runApp(RememMeApp());

class RememMeApp extends StatelessWidget {
  static const Color appColor = Color(0xFFA30131);

  @override
  Widget build(BuildContext ctx) {
    AppBarTheme appBarTheme = AppBarTheme(color: appColor);
    return BlocProvider(
        bloc: PreferenceBloc(),
        child: BlocProvider(
            bloc: OverviewBloc(VerseRepository()),
            child: MaterialApp(
                debugShowCheckedModeBanner: false,
                supportedLocales: [
                  // compare with _L10nsDelegate.isSupported
                  Locale('en'),
                  Locale('de'),
                ],
                localizationsDelegates: [
                  L10ns.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                ],
                onGenerateTitle: (BuildContext context) =>
                    L10ns.of(context).translate('appName'),
/*                localeResolutionCallback: (locale, supportedLocales) {
                  // Check if the current device locale is supported
                  for (var supportedLocale in supportedLocales) {
                    if (supportedLocale.languageCode == locale.languageCode &&
                        supportedLocale.countryCode == locale.countryCode) {
                      return supportedLocale;
                    }
                  }
                  // If the locale of the device is not supported, use the first one
                  // from the list (English, in this case).
                  return supportedLocales.first;
                },*/
                theme: ThemeData(
                    brightness: Brightness.light,
                    appBarTheme: appBarTheme,
                    primaryColor: Colors.indigo,
                    accentColor: Colors.orange,
                ),
                darkTheme: ThemeData(
                  brightness: Brightness.dark,
                  appBarTheme: appBarTheme,
                  primaryColor: Colors.indigoAccent,
                  accentColor: Colors.orangeAccent,
                ),
                home: OverviewPage())));
  }
}
