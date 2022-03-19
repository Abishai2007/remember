import 'package:remem_me/models/models.dart';

abstract class TaggedVersesState {
  final bool isBoxedView = true;
}

class InitialTaggedVersesState extends TaggedVersesState {}

class TaggedVersesLoadInProgress extends TaggedVersesState {}

class TaggedVersesFailure extends TaggedVersesState {}

class TaggedVersesLoadSuccess extends TaggedVersesState {
  final List<Verse> verses;
  final List<Tag> tags;
  final bool isUpdating;
  final bool isBoxedView;

  TaggedVersesLoadSuccess({
    required this.verses,
    required this.tags,
    this.isUpdating = false,
    this.isBoxedView = true,
  });

  @override  // not using Equatable since it seems to have problem with lists
  bool operator ==(o) =>
      o is TaggedVersesLoadSuccess &&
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

  TaggedVersesLoadSuccess copyWith(
      {List<Verse>? verses, bool? isUpdating, bool? isBoxedView}) {
    return TaggedVersesLoadSuccess(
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
