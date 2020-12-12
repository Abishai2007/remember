import 'package:bloc/bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/routes.dart';
import 'package:repository_http/repository_http.dart';

import 'blocs/entities/entities_event.dart';
import 'l10n.dart';
import 'theme.dart';

void main() {
  // We can set a Bloc's observer to an instance of `SimpleBlocObserver`.
  // This will allow us to handle all transitions and errors in SimpleBlocObserver.
  Bloc.observer = SimpleBlocObserver();
  runApp(
    // Provide top level blocs here, others in routes
    BlocProvider(
      create: (context) {
        return AccountsBloc(
          accountsRepository: AccountsRepositoryHttp(),
        )..add(EntitiesInitiated());
      },
      child: MultiBlocProvider(providers: [
        BlocProvider(
          create: (context) {
            return VersesBloc(
              versesRepository: VersesRepositoryHttp(),
              accountsBloc: BlocProvider.of<AccountsBloc>(context),
            );
          },
        ),
        BlocProvider(
          create: (context) {
            return TagsBloc(
              tagsRepository: TagsRepositoryHttp(),
              accountsBloc: BlocProvider.of<AccountsBloc>(context),
            );
          },
        ),
      ], child: BlocProvider(
        create: (context) {
          return TaggedVersesBloc(
            versesBloc: BlocProvider.of<VersesBloc>(context),
            tagsBloc: BlocProvider.of<TagsBloc>(context),
          );
        },
        child: VersesApp(),
      )),
    ),
  );
}

class VersesApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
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
      onGenerateRoute: RememMeRoutes.generateRoute,
    );
  }
}
