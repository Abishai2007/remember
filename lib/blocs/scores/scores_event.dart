import 'package:remem_me/blocs/blocs.dart';
import 'package:repository/repository.dart';

class Scored extends EntitiesAdded<ScoreEntity> {

  const Scored(super.entities, {super.persist});

  @override
  String toString() => 'Scored { verses: $entities }';
}
