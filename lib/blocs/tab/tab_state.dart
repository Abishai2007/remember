import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';

class TabState extends Equatable {
  final bool isBoxed;
  final Box box;

  const TabState(this.isBoxed, this.box);

  @override
  List<Object?> get props => [isBoxed, box];

  TabState copyWith(
      {bool? isBoxed, Box? box}) {
    return TabState(
      isBoxed ?? this.isBoxed,
      box ?? this.box,
    );
  }

  @override
  String toString() {
    return 'TabState { isBoxed: $isBoxed, box: $box }';
  }
}
