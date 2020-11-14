
import 'package:meta/meta.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:repository_core/repository_core.dart';

class VersesBloc extends EntitiesBloc<Verse, VersesRepository> {
  VersesBloc({@required versesRepository})
      : super(
            repository: versesRepository,
            initialState: EntitiesLoadInProgress<Verse>());
}
