
import 'package:flutter/material.dart';
import 'package:repository_core/repository_core.dart';

import '../../repository_http.dart';
import 'entities_repository.dart';

class ScoresRepositoryHttp extends EntitiesRepositoryHttp<ScoreEntity> implements ScoresRepository {
  static ScoresRepositoryHttp _instance;

  factory ScoresRepositoryHttp(AuthService authService) {
    if(_instance == null) {
      _instance = ScoresRepositoryHttp._internal('scores/', authService: authService);
    }
    return _instance;
  }

  ScoresRepositoryHttp._internal(String path, {@required authService}): super(path, authService: authService);

  @override
  ScoreEntity parseItem(Map<String, Object> json) {
    return ScoreEntity.fromJson(json);
  }

}