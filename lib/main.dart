import 'package:bloc/bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/routes.dart';
import 'package:remem_me/utils/theme.dart';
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
      theme: RememMeTheme.light,
      darkTheme: RememMeTheme.dark,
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
          L10ns.of(context).t8('app_name'),
      onGenerateRoute: RememMeRoutes.onGenerateRoute,
    );
  }

}
