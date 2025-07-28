import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:logging/logging.dart';
import 'package:repository/repository.dart';
import 'package:app_core/app_core.dart';

import '../models/models.dart';
import 'default_art.dart';

class PlaybackService {
  static final _log = Logger('PlaybackService');
  static PlaybackService? _instance;
  late Future<void> init;
  late DefaultArt _defaultArt;

  // ANR Prevention: Audio session timeouts
  static const Duration _sessionTimeout = Duration(seconds: 10);


  factory PlaybackService({DefaultArt? defaultArt}) {
    _instance ??= PlaybackService._internal();
    return _instance!;
  }

  PlaybackService._internal({DefaultArt? defaultArt}) {
    _defaultArt = defaultArt ?? DefaultArt();
    init = _defaultArt.init;
  }

  List<MediaItem> createMediaItems(List<Verse> verses) {
    return verses
        .map((verse) =>
        MediaItem(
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
              : _defaultArt.uri,
        ))
        .toList();
  }

  Future<bool> activateSession() async {
    try {
      return await InitializationHelper.withRetry(
        _performActivateSession,
        'Audio session activation',
        timeout: _sessionTimeout,
        maxAttempts: 2,
      );
    } catch (e) {
      _log.warning('Audio session activation failed, audio features disabled: $e');
      return false; // App continues without audio session
    }
  }
  
  Future<bool> _performActivateSession() async {
    final musicOff = Settings().getBool(Settings.SPEECH_MUSIC_OFF) ?? true;
    
    // Always get a fresh audio session instance
    final session = await AudioSession.instance;
    _log.fine('Created new audio session');

    // Build current configuration
    final currentConfig = AudioSessionConfiguration(
      avAudioSessionCategory: AVAudioSessionCategory.playback,
      avAudioSessionMode: AVAudioSessionMode.spokenAudio,
      avAudioSessionCategoryOptions: musicOff
          ? AVAudioSessionCategoryOptions.none
          : AVAudioSessionCategoryOptions.interruptSpokenAudioAndMixWithOthers,
      androidAudioAttributes: const AndroidAudioAttributes(
        contentType: AndroidAudioContentType.speech,
        usage: AndroidAudioUsage.media,
      ),
      androidAudioFocusGainType: AndroidAudioFocusGainType.gainTransientMayDuck,
      androidWillPauseWhenDucked: true,
    );

    _log.fine('Configuring audio session');
    try {
      await session.configure(currentConfig);
    } catch (e, stack) {
      _log.severe('Failed to configure audio session', e, stack);
      rethrow;
    }

    final activated = await session.setActive(true);
    _log.fine('Audio session activated: $activated');
    return activated;
  }


  PlaybackState played(PlaybackState playbackState, bool willPause, bool repeat, bool playlist) {
    return playbackState.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          MediaControl.pause,
          MediaControl.skipToNext
        ],
        processingState: AudioProcessingState.ready,
        playing: true,
        repeatMode: willPause
            ? AudioServiceRepeatMode.group
            : repeat
            ? playlist
            ? AudioServiceRepeatMode.all
            : AudioServiceRepeatMode.one
            : AudioServiceRepeatMode.none);
  }

  PlaybackState stopped(PlaybackState playbackState) {
    return playbackState.copyWith(
      controls: [],
      processingState: AudioProcessingState.idle,
      playing: false,
    );
  }

  PlaybackState paused(PlaybackState playbackState) {
    return playbackState.copyWith(
      controls: [MediaControl.stop, MediaControl.play, MediaControl.skipToNext],
      processingState: AudioProcessingState.ready,
      playing: false,
    );
  }
}