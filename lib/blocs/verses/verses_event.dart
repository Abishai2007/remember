import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository_core/repository_core.dart';

class VersesAccountSelected extends EntitiesEvent<Verse> {
  final AccountEntity account;

  const VersesAccountSelected(this.account);

  @override
  List<Object> get props => [account];

  @override
  String toString() => 'VersesAccountSelected { account: ${account.id} }';
}

