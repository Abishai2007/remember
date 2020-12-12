import 'dart:async';

import 'package:meta/meta.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/blocs/verses/verses_event.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository_core/repository_core.dart';

import '../blocs.dart';

class VersesBloc extends EntitiesBloc<Verse, VersesRepository> {
  final AccountsBloc accountsBloc;
  StreamSubscription accountsSubscription;

  VersesBloc({@required versesRepository, @required this.accountsBloc})
      : super(
            repository: versesRepository,
            initialState: EntitiesLoadInProgress<Verse>()) {
    accountsSubscription = accountsBloc.listen((state) {
      if (state is AccountsLoadSuccess) {
        add(EntitiesLoaded<Verse>(account: state.currentAccount.id));
      }
    });
  }

  @override
  Stream<EntitiesState<Verse>> mapEntitiesLoadedToState(
      EntitiesLoaded<Verse> event) async* {
    try {
      final verses = (await this.repository.load(account: event.account))
          .map<Verse>((VerseEntity entity) => Verse.fromEntity(
                entity,
                due: VerseService().due(
                    commit: entity.commit,
                    review: entity.review,
                    level: entity.level),
                color: VerseService().color(entity.level),
              ));
      yield EntitiesLoadSuccess<Verse>(
        verses.toList(),
      );
    } catch (e, s) {
      print('Exception details:\n $e');
      print('Stack trace:\n $s');
      yield EntitiesLoadFailure<Verse>();
    }
  }

  @override
  Future<void> close() {
    accountsSubscription.cancel();
    return super.close();
  }
}
