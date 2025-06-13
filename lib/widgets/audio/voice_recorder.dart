import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/status.dart';
import 'package:remem_me/services/audio_player_factory.dart';

import '../../theme.dart';

class AnimatedIconButton extends AnimatedWidget {
  final void Function() onPressed;

  const AnimatedIconButton({
    super.key,
    required AnimationController controller,
    required this.onPressed,
  }) : super(listenable: controller);

  static final _opacityTween = Tween<double>(begin: 0.64, end: 1);

  Animation<double> get _progress => listenable as Animation<double>;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Ink(
        decoration: ShapeDecoration(
            color: AppTheme.dark.colorScheme.surface.withValues(alpha: 0.24),
            shape: const CircleBorder()),
        child: IconButton(
            iconSize: 32,
            icon: Icon(
              Icons.mic,
              color:
                  Colors.white.withValues(alpha: _opacityTween.evaluate(_progress)),
            ),
            onPressed: onPressed),
      ),
    );
  }
}

class VoiceRecorder extends StatefulWidget {
  const VoiceRecorder({super.key});

  @override
  State<StatefulWidget> createState() {
    return VoiceRecorderState();
  }
}

class VoiceRecorderState extends State<VoiceRecorder>
    with TickerProviderStateMixin {
  static final _log = Logger('VoiceRecorderState');
  late final AnimationController _controller = AnimationController(
    duration: const Duration(milliseconds: 500),
    vsync: this,
  );
  late final AudioPlayer _player;
  late final _animation =
      CurvedAnimation(parent: _controller, curve: Curves.easeIn);

  @override
  void initState() {
    super.initState();
    _player = I<AudioPlayerFactory>().create();
    _player.setVolume(0.5);
    _animation.addStatusListener((status) {
      if (BlocProvider.of<VoiceBloc>(context).state.record == Status.active) {
        if (status == AnimationStatus.completed) {
          _controller.reverse();
        } else if (status == AnimationStatus.dismissed) {
          _controller.forward();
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
              controller: _controller,
              onPressed: () => _onPressed(state.record),
            )
          : const SizedBox.shrink();
    });
  }

  void _onPressed(Status status) async {
    if ([Status.none, Status.ready].contains(status)) {
      _controller.forward();
      await _player.setAsset('assets/audio/start_chime.mp3');
      _player.playerStateStream
          .firstWhere(
              (state) => state.processingState == ProcessingState.completed)
          .then(
              (_) => BlocProvider.of<VoiceBloc>(context).add(RecordStarted()));
      await _player.play();
    } else {
      BlocProvider.of<VoiceBloc>(context).add(RecordStopped());
      await _player.setAsset('assets/audio/stop_chime.mp3');
      await _player.play();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _player.stop().then((_) => _player.dispose());
    _controller.dispose();
    super.dispose();
  }
}
