import 'package:meta/meta.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/models/models.dart';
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
        .map<Verse>((VerseEntity entity) => Verse.fromEntity(entity));
    yield EntitiesLoadSuccess<Verse>(
      verses.toList(),
    );
    } catch (_) {
      yield EntitiesLoadFailure<Verse>();
    }
  }
}
