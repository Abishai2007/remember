import 'package:flutter/material.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:remem_me/ui/overview_page.dart';

import 'bloc/bloc_provider.dart';
import 'bloc/overview_bloc.dart';
import 'bloc/preference_bloc.dart';
import 'generated/i18n.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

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
                title: 'Remember Me',
                onGenerateTitle: (BuildContext context) =>
                    S.of(context).appName,
                localizationsDelegates: [
                  S.delegate,
                  // i18n plugin: https://github.com/long1eu/flutter_i18n
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: S.delegate.supportedLocales,
                // use English as the default locale
//            localeResolutionCallback: S.delegate.resolution(fallback: new Locale("en", "")),
                theme: ThemeData(
                    brightness: Brightness.light,
                    appBarTheme: appBarTheme,
                    primaryColor: Colors.indigo,
                    accentColor: Colors.orange),
                darkTheme: ThemeData(
                  brightness: Brightness.dark,
                  appBarTheme: appBarTheme,
                  primaryColor: Colors.indigoAccent,
                  accentColor: Colors.orangeAccent,
                ),
                home: OverviewPage())));
  }
}
