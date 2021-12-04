import 'package:flutter/material.dart';
import 'package:record/record.dart';

import '../../theme.dart';

class VoiceRecorder extends StatefulWidget {
  final void Function(String?) onRecord;

  const VoiceRecorder(this.onRecord, {Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return _VoiceRecorderState();
  }
}

class _VoiceRecorderState extends State<VoiceRecorder> {
  bool _isReady = false;
  bool _isRecording = false;
  final _recorder = Record();

  @override
  void initState() {
    super.initState();
    _recorder.hasPermission().then((value) => setState(() {
          _isReady = value;
        }));
  }

  @override
  Widget build(BuildContext ctx) {
    return IconButton(
        icon: Icon(
          Icons.mic,
          size: 32,
          color: AppTheme.dark.colorScheme.onPrimary
              .withOpacity(_isRecording ? 1.0 : 0.64),
        ),
        onPressed: _isRecording ? _stop : _start);
  }

  void _start() async {
    if (_isReady && !_isRecording) {
      try {
        await _recorder.start();
        bool isRecording = await _recorder.isRecording();
        setState(() => _isRecording = isRecording);
      } catch (e) {
        _isReady = false;
        print(e);
      }
    }
  }

  Future<void> _stop() async {
    final path = await _recorder.stop();
    setState(() => _isRecording = false);
    widget.onRecord(path);
    print('Recording saved as: $path');
  }
}
