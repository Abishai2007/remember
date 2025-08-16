import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';

/// Debug widget to check background task execution
class DebugWidgetBackground extends StatefulWidget {
  const DebugWidgetBackground({Key? key}) : super(key: key);

  @override
  State<DebugWidgetBackground> createState() => _DebugWidgetBackgroundState();
}

class _DebugWidgetBackgroundState extends State<DebugWidgetBackground> {
  String? _lastUpdate;
  
  @override
  void initState() {
    super.initState();
    _loadLastUpdate();
  }
  
  Future<void> _loadLastUpdate() async {
    final timestamp = await HomeWidget.getWidgetData<String>('lastBackgroundUpdate');
    setState(() {
      _lastUpdate = timestamp;
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text('Background Task Status'),
        subtitle: Text(_lastUpdate != null 
          ? 'Last update: $_lastUpdate' 
          : 'No background updates yet'),
        trailing: IconButton(
          icon: Icon(Icons.refresh),
          onPressed: _loadLastUpdate,
        ),
      ),
    );
  }
}