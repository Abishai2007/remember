import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:share_plus/share_plus.dart';

import '../blocs/blocs.dart';
import '../paths/paths.dart';
import '../screens/screens.dart';
import '../services/verse_service.dart';
import 'navigators.dart';

class ShareNavigator extends InnerNavigator {
  static final _log = Logger('ShareNavigator');

  ShareNavigator(super.navigatorKey, {super.key, required super.onNotify});

  @override
  Widget build(BuildContext ctx) {
    return _shareProviders(
      child: Builder(builder: (ctx) {
        final nav = BlocProvider.of<NavigationCubit>(ctx);
        final path = nav.state as SharePath;
        return Navigator(
            key: navigatorKey,
            pages: [
              FadeAnimationPage(
                  child: _flashcardScreen(path),
                  key: ValueKey('SharePage-${path.verseId}')),
              if (path is ShareStudyPath) MaterialPage(child: _studyScreen()),
            ],
            onPopPage: (route, result) {
              if (path is ChildPath) {
                nav.go((path as ChildPath).parent,
                    propagates: true); // propagates doesn't make a difference.
              }
              return popPage(route, result);
            });
      }),
    );
  }

  Widget _shareProviders({required Widget child}) {
    return BlocProvider<FlashcardBloc>(
        create: (ctx) => ShareFlashcardBloc(
            repository: I<EntitiesRepositoryHttp<VerseEntity>>()),
        child: child);
  }

  Widget _flashcardScreen(SharePath path) {
    final nav = I<NavigationCubit>();
    return FlashcardScreen(
      onStudy: (verse) => nav.go(path.study),
      onShare: (verse) async {
        Share.share('$WEB_URL/share/${verse.id}\n\n'
            '${verse.passage}\n\n'
            '${VerseService().subject(verse)}');
        return;
      },
    );
  }

  Widget _studyScreen() {
    return Builder(builder: (context) {
      final flashcardBloc = BlocProvider.of<FlashcardBloc>(context);
      return FutureBuilder<FlashcardState>(
          future: flashcardBloc.stream
              .startWith(flashcardBloc.state)
              .firstWhere((state) => state is FlashcardRun),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              final state = snapshot.data!;
              if (state is FlashcardRun) {
                return BlocProvider<StudyBloc>(
                    create: (ctx) => StudyBloc(flashcardBloc: flashcardBloc),
                    child: const StudyScreen());
              }
            }
            return const SizedBox.shrink();
          });
    });
  }
}
