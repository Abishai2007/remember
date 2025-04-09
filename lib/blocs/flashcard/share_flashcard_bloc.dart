import 'dart:async';
import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

import '../../models/collections/collections.dart';
import '../../models/models.dart';
import '../../paths/paths.dart';
import '../../routers/routers.dart';

class ShareFlashcardBloc extends FlashcardBloc {
  static final _log = Logger('ShareFlashcardBloc');
  final EntitiesRepositoryHttp<VerseEntity> repository;

  @override
  get defaultHints => const <FlashcardHint>{FlashcardHint.subtitle};

  late StreamSubscription _launchedSubscription;

  ShareFlashcardBloc({required this.repository})
      : super(const FlashcardLoadInProgress()) {
    _launchedSubscription = nav.propagateStream
        .startWith(nav.state)
        .where((path) => path is SharePath)
        .listen((path) {
      add(FlashcardInitiated((path as SharePath).verseId));
    });
  }

  @override
  Stream<FlashcardState> mapInitiatedToState(FlashcardInitiated event) async* {
    yield FlashcardLoadInProgress();
    final verse = await _fetchShareVerse(event.id);
    yield* mapLoadedToState(FlashcardLoaded(
        box: null,
        verses: [Verse.fromEntity(verse)],
        index: 0,
        inverse: false,
        discrete: true));
  }

  Future<ShareVerse> _fetchShareVerse(int id) async {
    final uri = await replicationUri('/v1/collections/${id.toString()}/');
    final response = await I<http.Client>().get(uri);
    if (response.statusCode == 200) {
      final body = json.decode(utf8.decode(response.body.codeUnits));
      return ShareVerse.fromJson(body);
    }
    throw FetchException(
        response.statusCode, 'Error fetching collection with id: $id');
  }

  @override
  Stream<FlashcardState> mapActionToState(FlashcardAction event) async* {
    if (state is! FlashcardRun) yield state;
    yield* nextStateFromAction(event);
  }

  @override
  Stream<FlashcardState> mapStudiedToState() async* {
    final path = nav.state;
    if (path is SharePath) {
      nav.go(path.study);
    }
  }

  @override
  void updateNavigation(int verseId) {
    final path = nav.state;
    if (path is SharePath) {
      nav.go(path.copyWith(verseId: verseId));
    }
  }

  @override
  bool isFlashcardPath(AppRoutePath path) {
    return true;
  }

  @override
  Future<void> close() {
    _launchedSubscription.cancel();
    return super.close();
  }
}
