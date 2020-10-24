library repository_hive;

import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:repository_hive/src/model_adapters/tag_adapter.dart';
import 'package:repository_hive/src/model_adapters/verse_adapter.dart';

import 'src/model_adapters/local_date_adapter.dart';
export 'src/repositories/verses_repository.dart';
export 'src/repositories/tags_repository.dart';


class RepositoryHiveService {
  static final RepositoryHiveService _instance = RepositoryHiveService._internal();

  factory RepositoryHiveService() {
    return _instance;
  }

  RepositoryHiveService._internal() ;

  var _isInitialized = false;

  init() async {
    if(!_isInitialized) {
      await Hive.initFlutter();
      Hive.registerAdapter(LocalDateAdapter());
      Hive.registerAdapter(VerseAdapter());
      Hive.registerAdapter(TagAdapter());
      _isInitialized = true;
    }
  }

}
