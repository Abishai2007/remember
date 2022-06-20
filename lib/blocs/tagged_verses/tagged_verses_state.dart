import 'package:remem_me/models/models.dart';

abstract class TaggedVersesState {}

class InitialTaggedVersesState extends TaggedVersesState {}

class TaggedVersesInProgress extends TaggedVersesState {}

class TaggedVersesFailure extends TaggedVersesState {}

class TaggedVersesSuccess extends TaggedVersesState {
  final List<Verse> verses;
  final List<Tag> tags;
  final bool isUpdating;

  TaggedVersesSuccess({
    required this.verses,
    required this.tags,
    this.isUpdating = false,
  });

  @override  // not using Equatable since it seems to have a problem with lists
  bool operator ==(o) =>
      o is TaggedVersesSuccess &&
      o.verses == verses &&
      o.tags == tags &&
      o.isUpdating == isUpdating;

  @override
  int get hashCode =>
      verses.hashCode ^
      tags.hashCode ^
      isUpdating.hashCode;
  TaggedVersesSuccess copyWith(
      {List<Verse>? verses, bool? isUpdating}) {
    return TaggedVersesSuccess(
      verses: verses ?? this.verses,
      tags: tags,
      isUpdating: isUpdating ?? this.isUpdating,
    );
  }

  @override
  String toString() {
    return 'TaggedVersesLoadSuccess { verses: ${verses.length}, tags: ${tags.length}, '
        'isUpdating: $isUpdating }';
  }
}
