import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_localized_locales/flutter_localized_locales.dart';
import 'package:time_machine/time_machine.dart';

import 'routers/routers.dart';
import 'theme.dart';

class App extends StatelessWidget {
  App({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      supportedLocales: const [
        // compare with _L10nsDelegate.isSupported
        Locale('en'),
        Locale('de'),
        Locale('es'),
      ],
      localizationsDelegates: const [
        L10n.delegate,
        LocaleNamesLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      onGenerateTitle: (BuildContext ctx) => L10n.of(ctx).t8('App.title'),
      scaffoldMessengerKey: scaffoldMessengerKey,
      routerDelegate: AuthRouterDelegate(),
      routeInformationParser: AppRouteInformationParser(),
    );
  }
}
