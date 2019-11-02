import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:remem_me/repository/label_repository.dart';
import 'package:remem_me/repository/score_repository.dart';
import 'package:remem_me/ui/overview_page.dart';
import 'package:remem_me/util/theme.dart';

import 'bloc/bloc_provider.dart';
import 'bloc/overview_bloc.dart';
import 'bloc/preference_bloc.dart';
import 'l10n.dart';
import 'repository/collection_repository.dart';
import 'repository/verse_repository.dart';

void main() => runApp(RememMeApp());

class RememMeApp extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    final prefs = PreferenceBloc();
    final overviewBloc = OverviewBloc(
        VerseRepository.instance, CollectionRepository.instance, LabelRepository.instance, ScoreRepository.instance, prefs);
    overviewBloc.init();

    return BlocProvider(
        // more flexible: https://pub.dev/packages/provider
        bloc: prefs,
        child: StreamBuilder(
            stream: prefs.getDouble$('prefTextScaleFactor'),
            builder: (BuildContext context, AsyncSnapshot<double> snapshot) =>
                MaterialApp(
                    builder: (BuildContext context, Widget child) {
                      final MediaQueryData data = MediaQuery.of(context);
                      return MediaQuery(
                          data: data.copyWith(
                              textScaleFactor: data.textScaleFactor *
                                  (snapshot.hasData ? snapshot.data : 1.0)),
                          child: child);
                    },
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
                    theme: RememMeTheme.light,
                    darkTheme: RememMeTheme.dark,
                    home: BlocProvider(
                        bloc: overviewBloc, child: OverviewPage()))));
  }
}
