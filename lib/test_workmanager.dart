import 'dart:async';
import 'package:flutter/material.dart';
import 'package:workmanager/workmanager.dart';
import 'update_home_widget_task.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize WorkManager
  await Workmanager().initialize(
    callbackDispatcher,
    isInDebugMode: true, // Enable debug logging
  );
  
  // Schedule immediate test
  await Workmanager().registerOneOffTask(
    'test-immediate',
    'widgetUpdate',
    initialDelay: Duration(seconds: 5),
    inputData: {'isTest': true},
  );
  
  print('WorkManager test scheduled - check logs in 5 seconds');
  
  // Keep app running
  runApp(MaterialApp(
    home: Scaffold(
      body: Center(
        child: Text('Check logs for WorkManager execution'),
      ),
    ),
  ));
}