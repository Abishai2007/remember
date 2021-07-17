import 'package:equatable/equatable.dart';
import 'package:repository_core/repository_core.dart';

abstract class BinState extends Equatable {
  const BinState();

  @override
  List<Object> get props => [];
}

class BinLoadInProgress extends BinState {}

class BinLoadSuccess extends BinState {
  final List<Entity> entities;
  final Map<int, Entity> selection;
  final bool isUpdating;

  const BinLoadSuccess(
      [this.entities = const [],
      this.selection = const {},
      this.isUpdating = false]);

  @override
  List<Object> get props => [entities, selection, isUpdating];

  @override
  String toString() => 'BinLoadSuccess { entities: ${entities.length}, '
      'selection: $selection, isUpdating: $isUpdating }';

  BinLoadSuccess copyWith({Map<int, Entity> selection, bool isUpdating}) {
    return BinLoadSuccess(
        this.entities, selection ?? this.selection, isUpdating ?? this.isUpdating);
  }
}

class BinLoadFailure extends BinState {
  final String errorMessage;

  BinLoadFailure(this.errorMessage);

  @override
  List<Object> get props => [errorMessage];

  @override
  String toString() {
    return 'BinLoadFailure { errorMessage: $errorMessage }';
  }
}
