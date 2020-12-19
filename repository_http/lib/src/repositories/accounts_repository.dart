
import 'package:flutter/material.dart';
import 'package:repository_core/repository_core.dart';

import '../../repository_http.dart';
import 'entities_repository.dart';

class AccountsRepositoryHttp extends EntitiesRepositoryHttp<AccountEntity> implements AccountsRepository {
  static AccountsRepositoryHttp _instance;

  factory AccountsRepositoryHttp(AuthBloc authBloc) {
    if(_instance == null) {
      _instance = AccountsRepositoryHttp._internal('accounts/', authBloc: authBloc);
    }
    return _instance;
  }

  AccountsRepositoryHttp._internal(String path, {@required authBloc}): super(path, authBloc: authBloc);


  @override
  AccountEntity parseItem(Map<String, Object> json) {
    return AccountEntity.fromJson(json);
  }

  @override
  List<AccountEntity> sample() {
    return [
      AccountEntity(
        'Test',
        id: 1,
      ),
      AccountEntity(
        'Demo',
        id: 2,
      ),
      AccountEntity(
        'My Verses',
        id: 3,
      ),
    ];

  }

}