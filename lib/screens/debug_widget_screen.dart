import 'package:flutter/material.dart';
import '../debug_widget_background.dart';

class DebugWidgetScreen extends StatelessWidget {
  const DebugWidgetScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Widget Background Debug'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const DebugWidgetBackground(),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Testing Instructions:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text('1. A one-time task should run 10 seconds after app start'),
                    Text('2. Check the timestamp above to verify execution'),
                    Text('3. Daily updates are scheduled for 2:01 AM'),
                    Text('4. Use "adb logcat | grep WorkManager" to see logs'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}