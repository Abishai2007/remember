import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:remem_me/services/home_widget_service.dart';
import 'package:repository/repository.dart';

import 'main.dart';
import 'models/verse.dart';

Future<bool> updateHomeWidgetTask(
    String taskName, Map<String, dynamic>? inputData) async {
  debugPrint('Workmanager().executeTask()');
  debugPrint('taskName: $taskName');
  debugPrint('inputData: ${jsonEncode(inputData)}');
  String storagePath = inputData?['storagePath'];
  setupLog();
  HiveUtil.init(storagePath);
  Hive.registerAdapter<Verse>(VerseAdapter()); // #10
  di.registerSingleton<Settings>(await Settings().init());
  return HomeWidgetService().updateFromStorage();
}
