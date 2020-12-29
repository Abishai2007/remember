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
    create: (ctx) => AuthBloc()..add(AuthLoadedFromSettings()),
    child: BlocProvider(
      create: (ctx) {
        return AccountsBloc(
          authBloc: BlocProvider.of<AuthBloc>(ctx),
          accountsRepository:
              AccountsRepositoryHttp(BlocProvider.of<AuthBloc>(ctx).service),
        );
      },
      child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (ctx) {
                return VersesBloc(
                  versesRepository: VersesRepositoryHttp(
                      BlocProvider.of<AuthBloc>(ctx).service),
                  accountsBloc: BlocProvider.of<AccountsBloc>(ctx),
                );
              },
            ),
            BlocProvider(
              create: (ctx) {
                return TagsBloc(
                  tagsRepository: TagsRepositoryHttp(
                      BlocProvider.of<AuthBloc>(ctx).service),
                  accountsBloc: BlocProvider.of<AccountsBloc>(ctx),
                );
              },
            ),
            BlocProvider(
              lazy: false,
              create: (ctx) {
                return ScoresBloc(
                  scoresRepository: ScoresRepositoryHttp(
                      BlocProvider.of<AuthBloc>(ctx).service),
                  accountsBloc: BlocProvider.of<AccountsBloc>(ctx),
                );
              },
            ),
          ],
          child: BlocProvider(
            create: (ctx) {
              return TaggedVersesBloc(
                versesBloc: BlocProvider.of<VersesBloc>(ctx),
                tagsBloc: BlocProvider.of<TagsBloc>(ctx),
              );
            },
            child: VersesApp(),
          )),
    ),
  ));
}

class VersesApp extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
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
      onGenerateTitle: (BuildContext ctx) => L10ns.of(ctx).t8('app_name'),
      onGenerateRoute: RememMeRoutes.generateRoute,
    );
  }
}
