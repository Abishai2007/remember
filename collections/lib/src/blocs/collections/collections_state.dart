import 'package:equatable/equatable.dart';

import '../../../collections.dart';

class CollectionsState extends Equatable {
  final List<Collection> collections;
  final bool isLoading;
  final String errorMessage;

  const CollectionsState(
      {this.collections = const [], this.isLoading = false, this.errorMessage});

  @override
  List<Object> get props => [collections, isLoading, errorMessage];

  @override
  String toString() => 'CollectionsState { collections: ${collections.length}, '
      'isLoading: $isLoading, errorMessage: $errorMessage }';

  CollectionsState copyWith({
    List<Collection> collections,
    bool isLoading,
    String errorMessage,
    List<String> nullValues = const [],
  }) =>
      CollectionsState(
        collections: collections ?? this.collections,
        isLoading: isLoading ?? this.isLoading,
        errorMessage: errorMessage ??
            (nullValues.contains('errorMessage') ? null : this.errorMessage),
      );
}
