import 'package:meta/meta.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository_core/repository_core.dart';

class VersesBloc extends EntitiesBloc<Verse, VersesRepository> {
  VersesBloc({@required versesRepository})
      : super(
            repository: versesRepository,
            initialState: EntitiesLoadInProgress<Verse>());

  @override
  Stream<EntitiesState<Verse>> mapEntitiesLoadedToState() async* {
    try {
      final verses = (await this.repository.load())
          .map<Verse>((VerseEntity entity) => Verse.fromEntity(
                entity,
                due: VerseService().due(commit: entity.commit, review: entity.review, level: entity.level),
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
}
