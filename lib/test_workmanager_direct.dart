import 'package:flutter/material.dart';
import 'package:workmanager/workmanager.dart';
import 'package:home_widget/home_widget.dart';

@pragma('vm:entry-point')
void testCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    print('[TEST] Background task executing: $task');
    
    try {
      // Save timestamp
      final timestamp = DateTime.now().toIso8601String();
      await HomeWidget.saveWidgetData<String>('testBackgroundUpdate', timestamp);
      print('[TEST] Saved timestamp: $timestamp');
      
      // Update widget
      await HomeWidget.updateWidget(
        name: 'StackWidgetProvider',
        androidName: 'StackWidgetProvider',
      );
      print('[TEST] Widget updated');
      
      return true;
    } catch (e) {
      print('[TEST] Error: $e');
      return false;
    }
  });
}

class TestWorkmanagerApp extends StatefulWidget {
  @override
  _TestWorkmanagerAppState createState() => _TestWorkmanagerAppState();
}

class _TestWorkmanagerAppState extends State<TestWorkmanagerApp> {
  String status = 'Initializing...';
  String? lastUpdate;
  
  @override
  void initState() {
    super.initState();
    _initWorkmanager();
  }
  
  Future<void> _initWorkmanager() async {
    try {
      await Workmanager().initialize(
        testCallbackDispatcher,
        isInDebugMode: true,
      );
      
      setState(() {
        status = 'WorkManager initialized';
      });
      
      // Schedule immediate task
      await Workmanager().registerOneOffTask(
        'test-immediate',
        'testTask',
        initialDelay: Duration(seconds: 5),
      );
      
      setState(() {
        status = 'Task scheduled - check in 5 seconds';
      });
      
      // Check for updates periodically
      _checkForUpdates();
    } catch (e) {
      setState(() {
        status = 'Error: $e';
      });
    }
  }
  
  void _checkForUpdates() async {
    while (mounted) {
      final timestamp = await HomeWidget.getWidgetData<String>('testBackgroundUpdate');
      if (timestamp != lastUpdate) {
        setState(() {
          lastUpdate = timestamp;
        });
      }
      await Future.delayed(Duration(seconds: 1));
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text('WorkManager Test')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Status: $status'),
              SizedBox(height: 20),
              Text('Last update: ${lastUpdate ?? 'None'}'),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  await Workmanager().registerOneOffTask(
                    'test-${DateTime.now().millisecondsSinceEpoch}',
                    'testTask',
                    initialDelay: Duration(seconds: 5),
                  );
                  setState(() {
                    status = 'New task scheduled';
                  });
                },
                child: Text('Schedule Another Task'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void main() {
  runApp(TestWorkmanagerApp());
}