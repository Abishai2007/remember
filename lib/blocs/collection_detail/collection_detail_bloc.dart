import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/routers/app_route_path.dart';
import 'package:remem_me/services/account_service.dart';
import 'package:remem_me/services/collection_service.dart';
import 'package:repository/repository.dart';

import '../../services/verse_service.dart';

class CollectionDetailBloc
    extends Bloc<CollectionDetailEvent, CollectionDetailState> {
  final CollectionService service;
  final TagsBloc tagsBloc;
  final TagsRepository tagsRepository;
  final VersesBloc versesBloc;
  final AccountsBloc accountsBloc;
  final AccountsRepository accountsRepository;
  final NavigationCubit nav;

  CollectionDetailBloc({
    required this.service,
    required this.accountsRepository,
    required this.accountsBloc,
    required this.tagsRepository,
    required this.tagsBloc,
    required this.versesBloc,
    required this.nav,
  }) : super(CollectionDetailInitialState()) {
    on<CollectionDetailEvent>(
        (event, emit) => emit.forEach(mapEventToState(event),
            onData: (CollectionDetailState result) => result),
        transformer: sequential()); // process events sequentially
  }

  Stream<CollectionDetailState> mapEventToState(
      CollectionDetailEvent event) async* {
    if (event is CollectionDetailLoaded) {
      yield* mapCollectionDetailLoadedToState(event);
    } else if (event is CollectionImported) {
      yield* mapCollectionImportedToState(event);
    } else if (event is CollectionDetailCleared) {
      yield* mapCollectionDetailClearedToState();
    }
  }

  Stream<CollectionDetailState> mapCollectionDetailLoadedToState(
      CollectionDetailLoaded event) async* {
    final collection = await service.fetchCollection(event.id);
    await AccountService().setPublisher(collection.publisher);
    final rankedVerses = collection.verses
        .map((verse) => verse.copyWith(
            rank: VerseService().rank(verse.reference, AccountService().books)))
        .toList();
    rankedVerses.sort(VerseService.compare(VerseOrder.CANON));
    yield CollectionDetailLoadSuccess(
        collection.copyWith(verses: rankedVerses));
  }

  Stream<CollectionDetailState> mapCollectionImportedToState(
      CollectionImported event) async* {
    final _state = state;
    if (_state is CollectionDetailLoadSuccess) {
      yield _state.copyWith(isUpdating: true);
      final account = (accountsBloc.state as AccountsLoadSuccess).current;
      final tag = TagEntity(_state.collection.label, accountId: account!.id);
      await tagsRepository.create(tag);
      tagsBloc.add(EntitiesAdded<TagEntity>([tag], persist: false));
      await accountsRepository.update(account.copyWith(importedDecks: <int>[
        ...account.importedDecks,
        _state.collection.id
      ]));
      versesBloc.add(EntitiesAdded(_state.collection.verses
          .map((verse) => verse.copyWith(
                id: IdGenerator().next(),
                accountId: account.id,
                tags: {tag.id: tag.text},
              ))
          .toList()));
      yield _state.copyWith(isUpdating: false);
      nav.go(HomePath());
    }
  }

  Stream<CollectionDetailState> mapCollectionDetailClearedToState() async* {
    await AccountService().setPublisher(null);
    yield CollectionDetailInitialState();
  }

  @override
  Future<void> close() async {
    await AccountService().setPublisher(null);
    super.close();
  }
}
