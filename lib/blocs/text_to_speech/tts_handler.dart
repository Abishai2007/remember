import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/text_to_speech/tts.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/blocs/text_to_speech/tts_controller.dart';
import 'package:repository/repository.dart';

import '../blocs.dart';

class Pending {
  final Speaking trigger;
  final Future<void> Function() callback;

  Pending(this.trigger, this.callback);
}

class TtsHandler extends BaseAudioHandler with QueueHandler {
  static final TtsHandler _instance = TtsHandler._internal();
  final TtsController _controller = TtsController();
  Pending? _pending;
  var _index = 0;
  var _repeat = false;
  var _verses = [];
  //var _status = Progress.STOP; processingState: AudioProcessingState.idle, playing: false,
  //var _status = Progress.PAUSE; processingState: AudioProcessingState.ready, playing: false,

  factory TtsHandler() {
    return _instance;
  }

  TtsHandler._internal();

  Future<TtsHandler> init() async {
    _controller.stream.listen((engineState) {
      if (_pending != null && _pending!.trigger == engineState) {
        _pending!.callback();
        _pending = null;
      }
    });
    return this;
  }

  set verses(List<Verse> verses) {
    _verses = verses;
    queue.add(verses
        .map((verse) => MediaItem(
      id: '${verse.id}',
      title: verse.reference,
      album: verse.topic,
      artist: verse.source,
    ))
        .toList());
  }

  set index(int index) {
    _index = index;
  }

  set repeat(bool repeat) {
    _repeat = repeat;
  }

  void setUp(List<Verse> verses, [int index = 0, bool repeat = false]) {
    this.verses = verses;
    this.index = index;
    this.repeat = repeat;
  }

  @override
  Future<void> play() async {
    final session = await AudioSession.instance;
    // flutter_tts doesn't activate the session, so we do it here. This
    // allows the app to stop other apps from playing audio while we are
    // playing audio.
    if (await session.setActive(true)) {
      // If we successfully activated the session, set the state to playing
      // and resume playback.
      mediaItem.add(queue.value[_index]);
      playbackState.add(playbackState.value.copyWith(
        controls: [MediaControl.pause, MediaControl.stop],
        processingState: AudioProcessingState.ready,
        playing: true,
      ));
      _speak(_index);
    }
  }

  @override
  Future<void> stop() async {
    playbackState.add(playbackState.value.copyWith(
      controls: [],
      processingState: AudioProcessingState.idle,
      playing: false,
    ));
    _controller.stop();
    await super.stop();
  }

  @override
  Future<void> pause() async {
    playbackState.add(playbackState.value.copyWith(
      controls: [MediaControl.play, MediaControl.stop],
      processingState: AudioProcessingState.ready,
      playing: false,
    ));
    _controller.stop();
  }

  @override
  Future<void> skipToNext() async {
    skipToQueueItem(_index + 1);
  }

  @override
  Future<void> skipToPrevious() async {
    skipToQueueItem(_index - 1);
  }

  @override
  Future<void> skipToQueueItem(int next) async {
    if (next >= 0 && next < queue.value.length) {
      if (playbackState.value.playing) {
        _pending = Pending(Speaking.completed, () async {
          _index = next;
          play();
        });
        _controller.stop();
      } else {
        _index = next;
        mediaItem.add(queue.value[_index]);
      }
    }
  }

  void _speak(int index) async {
    final next = _nextIndex(queue.value.length, index);
    if (next >= 0) {
      _pending = Pending(Speaking.completed, () async {
        this.index = next;
        play();
      });
    } else {
      _pending = Pending(Speaking.completed, stop);
    }
    _controller.speakVerse(_verses[index]);
  }

  int _nextIndex(int length, int index) {
    final playlist = Settings().getBool(Settings.SPEECH_PLAYLIST) ?? true;
    final repeat = Settings().getBool(Settings.SPEECH_REPEAT) ?? false;
    if (!playlist && repeat) return index;
    if (playlist) if (repeat)
      return (index + 1) % length;
    else if (index + 1 < length) return index + 1;
    return -1;
  }

}
