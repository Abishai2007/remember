import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:path_provider/path_provider.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/localization.dart';
import 'package:remem_me/screens/screens.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:verses_app_core/verses_app_core.dart';
import 'package:verses_repository_core/verses_repository_core.dart';
import 'package:repository_hive/repository_hive.dart';

import 'l10n.dart';

void main() {
  // We can set a Bloc's observer to an instance of `SimpleBlocObserver`.
  // This will allow us to handle all transitions and errors in SimpleBlocObserver.
  Bloc.observer = SimpleBlocObserver();
  runApp(
    BlocProvider(
      create: (context) {
        return VersesBloc(
          versesRepository: HiveRepository(),
        )..add(VersesLoaded());
      },
      child: VersesApp(),
    ),
  );
}

class VersesApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ArchSampleTheme.theme,

      supportedLocales: [
        // compare with _L10nsDelegate.isSupported
        Locale('en'),
        Locale('de'),
      ],
      localizationsDelegates: [
        L10ns.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        ArchSampleLocalizationsDelegate(),
        FlutterBlocLocalizationsDelegate(),
      ],
      onGenerateTitle: (BuildContext context) =>
          L10ns.of(context).translate('app_name'),
      routes: {
        ArchSampleRoutes.home: (context) {
          return MultiBlocProvider(
            providers: [
              BlocProvider<TabBloc>(
                create: (context) => TabBloc(),
              ),
              BlocProvider<FilteredVersesBloc>(
                create: (context) => FilteredVersesBloc(
                  versesBloc: BlocProvider.of<VersesBloc>(context),
                ),
              ),
              BlocProvider<ScoresBloc>(
                create: (context) => ScoresBloc(
                  versesBloc: BlocProvider.of<VersesBloc>(context),
                  scoreService: ScoreService()
                ),
              ),
            ],
            child: HomeScreen(),
          );
        },
        ArchSampleRoutes.addVerse: (context) {
          return AddEditScreen(
            key: ArchSampleKeys.addVerseScreen,
            onSave: (reference, passage) {
              BlocProvider.of<VersesBloc>(context).add(
                VerseAdded(Verse(reference, passage)),
              );
            },
            isEditing: false,
          );
        },
      },
    );
  }
}
