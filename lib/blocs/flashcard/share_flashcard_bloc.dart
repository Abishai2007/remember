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

class ShareFlashcardBloc extends FlashcardBloc {
  static final _log = Logger('ShareFlashcardBloc');
  final EntitiesRepositoryHttp<VerseEntity> repository;

  @override
  get defaultHints => const <FlashcardHint>{FlashcardHint.subtitle, FlashcardHint.extras};

  late StreamSubscription _navSubscription;

  ShareFlashcardBloc({required this.repository})
      : super(const FlashcardLoadInProgress()) {
    _navSubscription = nav.stream.startWith(nav.state).distinct((prev, next) {
      return prev is! SharePath && next is! SharePath || prev == next;
    }).listen((path) {
      if (path is! SharePath) {
        add(FlashcardCancelled());
      } else {
        add(FlashcardInitiated(path.verseId));
      }
    });
  }

  @override
  Stream<FlashcardState> mapEventToState(FlashcardEvent event) async* {
    yield* super.mapEventToState(event);
    if (event is FlashcardImported) {
      yield* mapImportedToState(event);
    }
  }

  @override
  Stream<FlashcardState> mapInitiatedToState(FlashcardInitiated event) async* {
    try {
      yield FlashcardLoadInProgress();
      final verse = await _fetchShareVerse(event.id);
      await I<CurrentAccount>().setPublisher(verse.publisher);
      yield* mapLoadedToState(FlashcardLoaded(
          box: VerseBox.ALL,
          verses: [verse],
          index: 0,
          inverse: false,
          discrete: true));
    } on FetchException {
      I<NavigationCubit>().go(CollectionsPath());
    }
  }

  @override
  Stream<FlashcardState> mapCancelledToState(FlashcardCancelled event) async* {
    await I<CurrentAccount>().setPublisher(null);
    yield* super.mapCancelledToState(event);
  }

  Stream<FlashcardState> mapImportedToState(FlashcardImported event) async* {
    final state = this.state;
    final account = I<CurrentAccount>().state;
    if (state is FlashcardRun && account is Account) {
      final verse = state.verse.copyWith(
        id: IdGenerator().next(),
        accountId: account.id,
      );
      I<VersesBloc>().add(EntitiesAdded<VerseEntity>([verse]));
      I<UndoBloc>().add(UndoAdded([
        Undo(EntityAction.create, [verse]),
      ]));
      nav.goHome();
    }
  }

  Future<ShareVerse> _fetchShareVerse(int id) async {
    final uri = await replicationUri('/v1/share/${id.toString()}/');
    final response = await I<http.Client>().get(uri);
    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      return ShareVerse.fromJson(body);
    }
    throw FetchException(
        response.statusCode, 'Error fetching share verse with id: $id');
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
    return true; // Cancel handled by _navSubscription; skip base class listener
  }

  @override
  Future<void> close() async {
    await I<CurrentAccount>().setPublisher(null);
    await _navSubscription.cancel();
    await super.close();
  }
}
