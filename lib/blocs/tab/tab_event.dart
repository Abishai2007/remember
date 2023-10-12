import 'package:equatable/equatable.dart';
import '../../models/box.dart';

abstract class TabEvent extends Equatable {
  const TabEvent();

  @override
  List<Object?> get props => [];
}

class TabUpdated extends TabEvent {
  final VerseBox box;
  final bool isLaunched;

  const TabUpdated(this.box, {this.isLaunched = false});

  @override
  List<Object?> get props => [box];

  @override
  String toString() => 'TabUpdated { tab: $box }';
}

class BoxedToggled extends TabEvent {}

