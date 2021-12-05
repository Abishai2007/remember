import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/status.dart';

import '../../theme.dart';

class VoiceRecorder extends StatefulWidget {
  final void Function(String?) onRecord;

  const VoiceRecorder(this.onRecord, {Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return VoiceRecorderState();
  }
}

class VoiceRecorderState extends State<VoiceRecorder> {
  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<VoiceBloc, VoiceState>(
        builder: (BuildContext ctx, VoiceState state) {
      final bloc = BlocProvider.of<VoiceBloc>(ctx);
      switch (state.record) {
        case Status.ready:
          return IconButton(
              icon: Icon(
                Icons.mic,
                size: 32,
                color: AppTheme.dark.colorScheme.onPrimary.withOpacity(0.64),
              ),
              onPressed: () => bloc.add(RecordStarted()));
        case Status.active:
          return IconButton(
              icon: Icon(
                Icons.mic,
                size: 32,
                color: AppTheme.dark.colorScheme.onPrimary,
              ),
              onPressed: () => bloc.add(RecordStopped()));
        default:
          return SizedBox.shrink();
      }
    });
  }
}
