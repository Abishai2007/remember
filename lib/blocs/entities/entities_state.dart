import 'package:equatable/equatable.dart';
import 'package:repository_core/repository_core.dart';

abstract class EntitiesState<T extends Entity> extends Equatable {
  const EntitiesState();

  @override
  List<Object> get props => [];
}

class EntitiesLoadInProgress<T extends Entity> extends EntitiesState<T> {}

class EntitiesLoadSuccess<T extends Entity> extends EntitiesState<T> {
  final List<T> entities;

  const EntitiesLoadSuccess([this.entities = const []]);

  @override
  List<Object> get props => [entities];

  @override
  String toString() => 'EntitiesLoadSuccess { entities: ${entities.length} }';
}


class EntitiesLoadFailure<T extends Entity> extends EntitiesState<T> {
  final String errorMessage;

  EntitiesLoadFailure(this.errorMessage);

  @override
  List<Object> get props => [errorMessage];

  @override
  String toString() {
    return 'EntitiesLoadFailure { errorMessage: $errorMessage }';
  }
}
