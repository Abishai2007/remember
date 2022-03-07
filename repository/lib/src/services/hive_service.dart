import 'dart:async';

import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../repository.dart';
import '../model_adapters/date_adapter.dart';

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
    Hive.registerAdapter(DateAdapter(0));
    Hive.registerAdapter(VerseAdapter(1));
    Hive.registerAdapter(TagAdapter(2));
    Hive.registerAdapter(AccountAdapter(3));
    Hive.registerAdapter(ScoreAdapter(4));
  }

  Future<void> init() => _init;
}
