import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:remem_me/blocs/text_to_speech/tts_controller.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';

class Pending {
  final Speaking trigger;
  final Future<void> Function() callback;

  Pending(this.trigger, this.callback);
}

class MediaProcessingState {
  final AudioProcessingState processingState;
  final MediaItem? mediaItem;

  MediaProcessingState(this.processingState, [this.mediaItem]);
}

class TtsHandler extends BaseAudioHandler with QueueHandler {
  static final TtsHandler _instance = TtsHandler._internal();
  final TtsController _controller = TtsController();
  late Uri _defaultArtUri;
  Pending? _pending;
  var _index = 0;
  bool _interrupted = false;
  var _verses = [];

  factory TtsHandler() {
    return _instance;
  }

  TtsHandler._internal() {
    _init();
  }

  Future<void> _init() async {
    _defaultArtUri = await _createDefaultArtUri();
    _controller.stream.listen((engineState) {
      if (_pending != null && _pending!.trigger == engineState) {
        _pending!.callback();
        _pending = null;
      }
    });
    final session = await AudioSession.instance;
    // Handle audio interruptions.
    session.interruptionEventStream.listen((event) {
      if (event.begin) {
        if (playbackState.value.playing) {
          pause();
          _interrupted = true;
        }
      } else {
        switch (event.type) {
          case AudioInterruptionType.pause:
          case AudioInterruptionType.duck:
            if (!playbackState.value.playing && _interrupted) {
              play();
            }
            break;
          case AudioInterruptionType.unknown:
            break;
        }
        _interrupted = false;
      }
    });
    // Handle unplugged headphones.
    session.becomingNoisyEventStream.listen((_) {
      if (playbackState.value.playing) pause();
    });
  }

  void setUp(List<Verse> verses, [int index = 0]) {
    queue.add(verses
        .map((verse) => MediaItem(
              id: '${verse.id}',
              title: verse.reference,
              album: verse.topic != null && verse.topic!.isNotEmpty
                  ? verse.source
                  : null,
              artist: verse.topic != null && verse.topic!.isNotEmpty
                  ? verse.topic
                  : verse.source,
              artUri: verse.image != null
                  ? Uri.parse(verse.image!)
                  : _defaultArtUri,
            ))
        .toList());
    _verses = verses;
    _index = index;
  }

  @override
  Future<void> play({bool isNextPaused = false}) async {
    final session = await AudioSession.instance;
    // flutter_tts doesn't activate the session, so we do it here. This
    // allows the app to stop other apps from playing audio while we are
    // playing audio.
    if (await session.setActive(true)) {
      // If we successfully activated the session, set the state to playing
      // and resume playback.
      mediaItem.add(queue.value[_index]);
      playbackState.add(playbackState.value.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          MediaControl.pause,
          MediaControl.skipToNext
        ],
        processingState: AudioProcessingState.ready,
        playing: true,
      ));
      _speak(_index, isNextPaused);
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
    _interrupted = false;
    mediaItem.add(queue.value[_index]);
    playbackState.add(playbackState.value.copyWith(
      controls: [MediaControl.stop, MediaControl.play, MediaControl.skipToNext],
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
        _pending = Pending(Speaking.cancelled, () async {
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

  void _speak(int index, bool isNextPaused) async {
    final next = _nextIndex(queue.value.length, index);
    if (next >= 0) {
      _pending = Pending(Speaking.completed, () async {
        _index = next;
        isNextPaused ? pause() : play();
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

  /// A stream reporting the combined state of the current playback state
  /// and the current media item.
  Stream<MediaProcessingState> get mediaProcessing =>
      Rx.combineLatest2<PlaybackState, MediaItem?, MediaProcessingState>(
          playbackState,
          mediaItem,
          (playbackState, mediaItem) =>
              MediaProcessingState(playbackState.processingState, mediaItem));

  Future<Uri> _createDefaultArtUri() async {
    if(kIsWeb) return Uri.parse('assets/icon/app.png');
    Directory appDir = await getApplicationDocumentsDirectory();
    ByteData bytes = await rootBundle.load('assets/icon/app.png');
    File _file = File(join(appDir.path, 'app.png'));
    File _newFile = await _file.writeAsBytes(bytes.buffer.asUint8List());
    return Uri.file(_newFile.path);
  }
}
