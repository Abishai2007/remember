import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:remem_me/models/models.dart';


abstract class TaggedVersesState extends Equatable {
  const TaggedVersesState();

  @override
  List<Object> get props => [];
}

class TaggedVersesLoadInProgress extends TaggedVersesState {}
class TaggedVersesFailure extends TaggedVersesState {}


class TaggedVersesLoadSuccess extends TaggedVersesState {
  final List<Verse> verses;
  final List<Tag> tags;

  const TaggedVersesLoadSuccess({@required this.verses, @required this.tags,});

  @override
  List<Object> get props => [verses, tags];

  @override
  String toString() {
    return 'TaggedVersesLoadSuccess { verses: ${verses.length}, tags: ${tags.length} }';
  }
}
