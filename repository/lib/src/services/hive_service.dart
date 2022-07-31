import 'dart:async';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:repository/src/model_adapters/locale_adapter.dart';

import '../../repository.dart';

/// Registers Hive adapters
/// Note: Since int keys are limited to 32 bit, convert them to String
///
class HiveService {
  static final HiveService _instance = HiveService._internal();

  factory HiveService() {
    return _instance;
  }

  HiveService._internal() : _init = _registerAdapters();

  final Future<void> _init;

  static Future<void> _registerAdapters() async {
    await Hive.initFlutter();
    Hive.registerAdapter(LocalDateAdapter());
    Hive.registerAdapter(VerseEntityAdapter());
    Hive.registerAdapter(TagEntityAdapter());
    Hive.registerAdapter(AccountEntityAdapter());
    Hive.registerAdapter(ScoreEntityAdapter());
    Hive.registerAdapter(LocaleAdapter());
  }

  Future<void> init() => _init;
}
