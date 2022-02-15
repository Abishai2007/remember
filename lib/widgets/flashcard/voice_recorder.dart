import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/status.dart';

import '../../theme.dart';

class AnimatedIconButton extends AnimatedWidget {
  final void Function() onPressed;

  const AnimatedIconButton({
    Key? key,
    required Animation<double> animation,
    required this.onPressed,
  }) : super(key: key, listenable: animation);

  static final _opacityTween = Tween<double>(begin: 0.6, end: 1);

  @override
  Widget build(BuildContext context) {
    final animation = listenable as Animation<double>;
    return Center(
      child: IconButton(
          icon: Icon(
            Icons.mic,
            size: 32,
            color: AppTheme.dark.colorScheme.onPrimary
                .withOpacity(_opacityTween.evaluate(animation)),
          ),
          onPressed: onPressed),
    );
  }
}

class VoiceRecorder extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return VoiceRecorderState();
  }
}

class VoiceRecorderState extends State<VoiceRecorder>
    with SingleTickerProviderStateMixin {
  late Animation<double> animation;
  late AnimationController controller;
  late AudioPlayer _player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _player.setVolume(0.5);
    controller = AnimationController(
        duration: const Duration(milliseconds: 500), vsync: this);
    animation = CurvedAnimation(parent: controller, curve: Curves.easeIn)
      ..addStatusListener((status) {
        if(BlocProvider.of<VoiceBloc>(context).state.record == Status.active) {
          if (status == AnimationStatus.completed) {
            controller.reverse();
          } else if (status == AnimationStatus.dismissed) {
            controller.forward();
          }
        }
      });
  }

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<VoiceBloc, VoiceState>(
        builder: (BuildContext ctx, VoiceState state) {
      return [Status.none, Status.ready, Status.active].contains(state.record)
          ? AnimatedIconButton(
              animation: animation,
              onPressed: () => _onPressed(state.record),
            )
          : SizedBox.shrink();
    });
  }

  void _onPressed(Status status) async {
    if([Status.none, Status.ready].contains(status)) {
      controller.forward();
      await _player.setAsset('assets/audio/start_chime.mp3');
      _player.playerStateStream
          .firstWhere(
              (state) => state.processingState == ProcessingState.completed)
          .then((_) =>
          BlocProvider.of<VoiceBloc>(context).add(RecordStarted()));
      await _player.play();
    } else {
      BlocProvider.of<VoiceBloc>(context).add(RecordStopped());
      await _player.setAsset('assets/audio/stop_chime.mp3');
      await _player.play();
      controller.reset();
    }
  }

  @override
  void dispose() {
    _player.dispose();
    controller.dispose();
    super.dispose();
  }
}
