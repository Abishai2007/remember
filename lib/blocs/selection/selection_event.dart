import 'package:equatable/equatable.dart';

class SelectionUpdated extends Equatable {
  final List<int> ids;

  const SelectionUpdated(this.ids);

  @override
  List<Object> get props => [ids];

  @override
  String toString() => 'SelectionUpdated { ids: $ids }';
}

