import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';

class AccountsLoadSuccess extends EntitiesLoadSuccess<AccountEntity> {
  final Account? current;
  final EntitiesState<AccountEntity>? previous;

  const AccountsLoadSuccess(List<AccountEntity> accounts,
      {required this.current, bool isUpdating = false, required this.previous})
      : super(accounts, isUpdating);

  @override
  List<Object?> get props => super.props + [current];

  AccountsLoadSuccess copyWith({
    Account? current,
    List<AccountEntity>? entities,
    bool? isUpdating,
    EntitiesState<AccountEntity>? previous,
  }) {
    return AccountsLoadSuccess(
      entities ?? this.entities,
      current: current ?? this.current,
      isUpdating: isUpdating ?? this.isUpdating,
      previous: previous ?? this.previous,
    );
  }

  @override
  String toString() => 'AccountsLoadSuccess { current: $current, '
      'entities: ${entities.runtimeType}(${entities.length}), '
      'isUpdating: $isUpdating, previous: $previous }';
}
