import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';

class TabState extends Equatable {
  final bool isBoxed;
  final VerseBox box;
  final int launches;  // recreates the HomeScreen after launch from HomeWidget
  final bool isInitialized;

  const TabState(this.isBoxed, this.box, [this.launches = 0, this.isInitialized = true]);

  @override
  List<Object?> get props => [isBoxed, box, launches, isInitialized];

  TabState copyWith(
      {bool? isBoxed, VerseBox? box, int? launches, bool? isInitialized}) {
    assert(box != VerseBox.ALL);
    return TabState(
      isBoxed ?? this.isBoxed,
      box ?? this.box,
      launches ?? this.launches,
      isInitialized ?? this.isInitialized,
    );
  }

  @override
  String toString() {
    return 'TabState { isBoxed: $isBoxed, box: $box, restarts: $launches, isInitialized: $isInitialized }';
  }
}
