import 'package:remem_me/models/models.dart';

abstract class TaggedVersesState {
  final bool isBoxedView = true;
}

class InitialTaggedVersesState extends TaggedVersesState {}

class TaggedVersesInProgress extends TaggedVersesState {}

class TaggedVersesFailure extends TaggedVersesState {}

class TaggedVersesSuccess extends TaggedVersesState {
  final List<Verse> verses;
  final List<Tag> tags;
  final bool isUpdating;
  final bool isBoxedView;

  TaggedVersesSuccess({
    required this.verses,
    required this.tags,
    this.isUpdating = false,
    this.isBoxedView = true,
  });

  @override  // not using Equatable since it seems to have a problem with lists
  bool operator ==(o) =>
      o is TaggedVersesSuccess &&
      o.verses == verses &&
      o.tags == tags &&
      o.isUpdating == isUpdating &&
      o.isBoxedView == isBoxedView;

  @override
  int get hashCode =>
      verses.hashCode ^
      tags.hashCode ^
      isUpdating.hashCode ^
      isBoxedView.hashCode;

  TaggedVersesSuccess copyWith(
      {List<Verse>? verses, bool? isUpdating, bool? isBoxedView}) {
    return TaggedVersesSuccess(
      verses: verses ?? this.verses,
      tags: this.tags,
      isUpdating: isUpdating ?? this.isUpdating,
      isBoxedView: isBoxedView ?? this.isBoxedView,
    );
  }

  @override
  String toString() {
    return 'TaggedVersesLoadSuccess { verses: ${verses.length}, tags: ${tags.length}, '
        'isUpdating: $isUpdating, isBoxedView: $isBoxedView }';
  }
}
