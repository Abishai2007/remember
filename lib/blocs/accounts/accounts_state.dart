import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';

class AccountsLoadSuccess extends EntitiesLoadSuccess<AccountEntity> {
  final Account? current;

  const AccountsLoadSuccess(this.current, List<AccountEntity> accounts,
      [bool isUpdating = false])
      : super(accounts, isUpdating);

  @override
  List<Object?> get props => super.props + [current];

  AccountsLoadSuccess copyWith(
      {Account? currentAccount,
      List<AccountEntity>? entities,
      bool? isUpdating}) {
    return AccountsLoadSuccess(currentAccount ?? currentAccount,
        entities ?? this.entities, isUpdating ?? this.isUpdating);
  }

  @override
  String toString() => 'AccountsLoadSuccess { current: $current, '
      'entities: ${entities.runtimeType}(${entities.length}), isUpdating: $isUpdating }';
}
