import 'package:just_audio/just_audio.dart';

/// Factory class for creating AudioPlayer instances
/// This allows mocking of the AudioPlayer in tests
class AudioPlayerFactory {
  /// Creates a new AudioPlayer instance
  AudioPlayer create() => AudioPlayer();
}
