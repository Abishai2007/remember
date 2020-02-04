import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_stetho/flutter_stetho.dart';
import 'package:provider/provider.dart';
import 'package:remem_me/l10n.dart';
import 'package:remem_me/repository/preference_repository.dart';
import 'package:remem_me/repository/score_repository.dart';
import 'package:remem_me/repository/tag_repository.dart';
import 'package:remem_me/util/theme.dart';

import 'bloc/overview_bloc.dart';
import 'bloc/preference_bloc.dart';
import 'bloc/replication_bloc.dart';
import 'repository/deck_repository.dart';
import 'repository/verse_repository.dart';
import 'ui/overview/overview_page.dart';

void main() {
  Stetho.initialize();
  runApp(RememMeApp());
}

class RememMeApp extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    final prefs = PreferenceBloc(PreferenceRepository.instance);
    final replication = ReplicationBloc(
      VerseRepository.instance,
      DeckRepository.instance,
      TagRepository.instance,
      ScoreRepository.instance,
      prefs,
    );
    final overviewBloc = OverviewBloc(
        VerseRepository.instance,
        DeckRepository.instance,
        TagRepository.instance,
        ScoreRepository.instance,
        prefs,
        replication);
    overviewBloc.init();

    return MultiProvider(
        providers: [
          Provider<PreferenceBloc>.value(value: prefs),
          Provider<ReplicationBloc>.value(value: replication)
        ],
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
                    theme: RememMeTheme.light,
                    darkTheme: RememMeTheme.dark,
                    home: Provider.value(
                        value: overviewBloc, child: OverviewPage()))));
  }
}
