import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:just_audio/just_audio.dart';
import 'package:record/record.dart';
import 'package:remem_me/models/status.dart';

part 'voice_event.dart';
part 'voice_state.dart';

class VoiceBloc extends Bloc<VoiceEvent, VoiceState> {
  final _recorder = Record();
  AudioSource? _source;
  final _player = AudioPlayer();
  late StreamSubscription<PlayerState> _playerStateChangedSubscription;

  VoiceBloc() : super(VoiceState(Status.none, Status.none)) {
    on<RecordPrepared>(_onRecordPrepared);
    on<RecordStarted>(_onRecordStarted);
    on<RecordStopped>(_onRecordStopped);
    on<PlayPrepared>(_onPlayPrepared);
    on<PlayStarted>(_onPlayStarted);
    on<PlayCompleted>(_onPlayCompleted);

    add(RecordPrepared());
  }

  void _onRecordPrepared(_, Emitter<VoiceState> emit) async {
    final isAllowed = await _recorder.hasPermission();
    emit(state.copyWith(record: isAllowed ? Status.ready : Status.forbidden));
  }

  void _onRecordStarted(_, Emitter<VoiceState> emit) async {
    if (state.record == Status.ready) {
      try {
        await _recorder.start();
        bool isActive = await _recorder.isRecording();
        if (!isActive) throw Exception('No valid recording session');
        emit(state.copyWith(record: Status.active));
      } catch (e) {
        emit(state.copyWith(record: Status.broken));
        print(e);
      }
    }
  }

  void _onRecordStopped(_, Emitter<VoiceState> emit) async {
    final path = await _recorder.stop();
    if (path == null) {
      emit(state.copyWith(record: Status.broken));
      print('Recording not saved.');
    } else {
      _source = AudioSource.uri(Uri.parse(path));
      emit(state.copyWith(record: Status.done));
      print('Recording saved as: $path');
    }
  }

  void _onPlayPrepared(_, Emitter<VoiceState> emit) async {
    _playerStateChangedSubscription =
        _player.playerStateStream.listen((state) async {
      if (state.processingState == ProcessingState.completed) {
        add(PlayCompleted());
      }
    });
    if (_source != null) {
      await _player.setAudioSource(_source!);
      emit(state.copyWith(play: Status.ready));
      add(PlayStarted());
    }
  }

  void _onPlayStarted(_, Emitter<VoiceState> emit) async {
    if(state.play == Status.ready) {
      await _player.play();
      emit(state.copyWith(play: Status.active));
    }
  }

  void _onPlayCompleted(_, Emitter<VoiceState> emit) async {
    await _player.stop();
    emit(state.copyWith(play: Status.done));
  }

  @override
  Future<void> close() async {
    _playerStateChangedSubscription.cancel();
    _player.dispose();
    super.close();
  }

}
