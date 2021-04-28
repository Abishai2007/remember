import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository_core/repository_core.dart';


abstract class TaggedVersesEvent extends Equatable {
  const TaggedVersesEvent();
  @override
  List<Object> get props => [];
}

class VersesUpdated extends TaggedVersesEvent {
  final List<Verse> verses;

  const VersesUpdated(this.verses);

  @override
  List<Object> get props => [verses];

  @override
  String toString() => 'VersesUpdated { verses: ${verses.length} }';
}

class TaggedVersesReloaded extends TaggedVersesEvent {}
class VersesFailed extends TaggedVersesEvent {}

class TagsUpdated extends TaggedVersesEvent {
  final List<TagEntity> tags;

  const TagsUpdated(this.tags);

  @override
  List<Object> get props => [tags];

  @override
  String toString() => 'TagsUpdated { tags: ${tags.length} }';
}
