import 'package:flutter/material.dart';
import 'package:bloc/bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:verses_app_core/verses_app_core.dart';
import 'package:verses_repository_local_storage/verses_repository_local_storage.dart';
import 'package:flutter_verses/localization.dart';
import 'package:flutter_verses/blocs/blocs.dart';
import 'package:flutter_verses/models/models.dart';
import 'package:flutter_verses/screens/screens.dart';

void main() {
  // We can set a Bloc's observer to an instance of `SimpleBlocObserver`.
  // This will allow us to handle all transitions and errors in SimpleBlocObserver.
  Bloc.observer = SimpleBlocObserver();
  runApp(
    BlocProvider(
      create: (context) {
        return VersesBloc(
          versesRepository: const LocalStorageRepository(
            localStorage: const FileStorage(
              '__flutter_bloc_app__',
              getApplicationDocumentsDirectory,
            ),
          ),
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
      title: FlutterBlocLocalizations().appTitle,
      theme: ArchSampleTheme.theme,
      localizationsDelegates: [
        ArchSampleLocalizationsDelegate(),
        FlutterBlocLocalizationsDelegate(),
      ],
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
              BlocProvider<StatsBloc>(
                create: (context) => StatsBloc(
                  versesBloc: BlocProvider.of<VersesBloc>(context),
                ),
              ),
            ],
            child: HomeScreen(),
          );
        },
        ArchSampleRoutes.addVerse: (context) {
          return AddEditScreen(
            key: ArchSampleKeys.addVerseScreen,
            onSave: (task, note) {
              BlocProvider.of<VersesBloc>(context).add(
                VerseAdded(Verse(task, note: note)),
              );
            },
            isEditing: false,
          );
        },
      },
    );
  }
}
