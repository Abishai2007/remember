import 'dart:async';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localized_locales/flutter_localized_locales.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/routers/routers.dart';
import 'package:remem_me/services/text_service.dart';
import 'package:repository/repository.dart';

import '../blocs/blocs.dart';
import '../models/models.dart';
import '../util/util.dart';
import '../util/platform_channel_guard.dart';

enum EngineState { started, paused, cancelled, completed }

/// Text-to-Speech service with ANR-safe initialization
/// 
/// INITIALIZATION PROCESS:
/// 1. Basic Init (fast, ~1ms): Sets up event handlers, starts engine init in background
/// 2. Engine Init (slow, ~100-500ms): Configures TTS engine, loads voices - happens async
/// 
/// PUBLIC METHODS:
/// - init(): Called once during app startup - fast, non-blocking
/// - speakText(): Waits for engine to be ready before speaking
/// - stop(): Can be called immediately after basic init
/// - voices: Returns current voice list, triggers init if needed
///
/// THREAD SAFETY:
/// - All public methods are safe to call from any thread
/// - Engine initialization happens in background to prevent ANR
/// - App remains responsive during TTS setup
class TtsService {
  static final _log = Logger('TtsService');
  FlutterTts? _flutterTts;
  String _currentEngine = '';
  bool _isStopRequested = false;
  String? _key;
  final completeHandlers = <MapEntry<String, Function>>[];
  final cancelHandlers = <MapEntry<String, Function>>[];
  final errorHandlers = <MapEntry<String, Function>>[];
  List<String> _chunks = const [];
  List<Voice> _voices = const [];

  // Initialization state tracking
  bool _basicInitComplete = false;  // Handlers set, ready for basic operations
  bool _engineInitComplete = false; // Engine configured, ready for speech
  Future<void>? _basicInitFuture;
  Future<void>? _engineInitFuture;

  static final TtsService _instance = TtsService._internal();

  factory TtsService() {
    return _instance;
  }

  TtsService._internal();
  
  /// Lazy getter for FlutterTts instance to prevent duplicate engine connections
  FlutterTts get _tts {
    if (_flutterTts == null) {
      _log.fine('Creating FlutterTts instance');
      _flutterTts = FlutterTts();
    }
    return _flutterTts!;
  }
  
  /// Initialize TTS service - called once during app startup
  /// This is fast and non-blocking to prevent ANRs
  Future<void> init() async {
    _basicInitFuture ??= _performBasicInit();
    return _basicInitFuture!;
  }
  
  /// Ensure basic initialization is complete before any TTS operation
  Future<void> _ensureBasicInit() async {
    if (!_basicInitComplete) {
      await init();
    }
  }
  
  /// Ensure engine is fully ready before speech operations
  /// This may take longer as it initializes the TTS engine
  Future<void> _ensureEngineReady() async {
    await _ensureBasicInit();
    if (!_engineInitComplete && _engineInitFuture != null) {
      await _engineInitFuture!;
    }
  }
  
  /// Perform basic initialization (fast, non-blocking)
  /// Sets up handlers and starts engine initialization in background
  Future<void> _performBasicInit() async {
    try {
      _setupEventHandlers();
      _startEngineInitialization();
      _basicInitComplete = true;
      _log.info('TTS basic initialization complete');
    } catch (e) {
      _log.warning('TTS basic initialization failed: $e');
      // Continue without TTS functionality
    }
  }

  /// Start engine initialization in background to prevent ANR
  void _startEngineInitialization() {
    _engineInitFuture = Future.microtask(() async {
      try {
        _log.info('Starting TTS engine initialization...');
        await _initializeTtsEngine();
        _engineInitComplete = true;
        _log.info('TTS engine initialization complete');
      } catch (e) {
        _log.warning('TTS engine initialization failed: $e');
        // App continues to work, just without TTS
      }
    });
  }
  
  /// Set up TTS event handlers (fast operation)
  void _setupEventHandlers() {
    _tts.setCompletionHandler(() {
      I<TranscriptionCubit>().clear(TranscriptionMode.caption);
      if (_isStopRequested) {
        _notify(cancelHandlers);
      } else {
        if (_chunks.isNotEmpty) _chunks.removeAt(0);
        _chunks.isEmpty ? _notify(completeHandlers) : _speakNextChunk();
      }
    });
    _tts.setCancelHandler(() {
      I<TranscriptionCubit>().clear(TranscriptionMode.caption);
      _notify(cancelHandlers);
    });
    _tts.setErrorHandler((e) {
      _log.warning('TtsService error: $e');
      I<TranscriptionCubit>().clear(TranscriptionMode.caption);
      if(e == 'interrupted') {
        // Web platform fires 'interrupted' instead of cancel event
        // Treat it like a cancel to match mobile behavior
        _notify(cancelHandlers);
      } else {
        _notify(errorHandlers);
      }
    });
    _tts.setVoicesChangedHandler(() {
      _loadAvailableVoices();
    });
  }
  
  /// Initialize the TTS engine (potentially slow operation)
  /// This is where ANRs were happening before
  Future<void> _initializeTtsEngine() async {
    // Configure the TTS engine - this can be slow
    await _configureEngine();
    
    // Set speech completion behavior
    await _tts.awaitSpeakCompletion(true);
    
    // Load available voices
    await _loadAvailableVoices();
  }

  /// Load available voices (async, non-blocking)
  Future<void> _loadAvailableVoices() async {
    if (isVoiceSelectable && _basicInitComplete) {
      try {
        // Use PlatformChannelGuard to prevent ANR with circuit breaker protection
        final voices = await PlatformChannelGuard.execute<List<dynamic>?>(
          'flutter_tts.getVoices',
          () async => await _tts.getVoices as List<dynamic>?,
          timeout: const Duration(seconds: 5),
          fallbackValue: [],
        );
        
        if (voices is List<dynamic>) {
          _voices = voices
              .where((item) =>
                  item is Map && item['name'] != null && item['locale'] != null)
              .map((item) => Voice(
                    name: item['name']!,
                    idiom: item['locale']!,
                  ))
              .sorted((a, b) => a.idiom.compareTo(b.name) != 0
                  ? a.idiom.compareTo(b.idiom)
                  : a.name.compareTo(b.name))
              .toList();
        }
      } catch (e) {
        _log.warning('Failed to update voices: $e');
      }
    }
  }


  void _notify(List<MapEntry<String, Function>> handlers) {
    handlers.where((item) => item.key == _key).forEach((item) => item.value());
  }

  void registerCompleteHandler(String key, Function fn) {
    completeHandlers.add(MapEntry(key, fn));
  }

  void registerCancelHandler(String key, Function fn) {
    cancelHandlers.add(MapEntry(key, fn));
  }

  void registerErrorHandler(String key, Function fn) {
    errorHandlers.add(MapEntry(key, fn));
  }

  Future<void> stop() async {
    await _ensureBasicInit();
    _isStopRequested = true;
    if (_basicInitComplete) {
      try {
        var result = await _tts.stop();
        _log.fine('TtsService.stop result: $result');
      } catch (e) {
        _log.warning('TtsService.stop failed: $e');
      }
    }
  }

  Future<void> speakText(String key, String text, Locale locale,
      {bool isResumed = false}) async {
    await _ensureBasicInit();
    
    if (!_basicInitComplete) {
      _log.warning('TTS not initialized, skipping speech request');
      _notify(errorHandlers);
      return;
    }

    try {
      await _ensureEngineReady();
      if (locale.languageCode == 'he') text = TextService().removeVowels(text);
      _isStopRequested = false;
      _key = key;
      await _configureEngine();
      await _updateVoice(locale);
      if (!isResumed || _chunks.isEmpty) _chunks = TextService().lines(text);
      await _speakNextChunk();
    } catch (e) {
      _log.warning('TtsService.speakText failed: $e');
      _notify(errorHandlers);
    }
  }

  Iterable<Voice> get voices {
    // Trigger initialization if not done yet, but don't wait
    if (!_basicInitComplete) {
      _ensureBasicInit();
    }
    return _voices;
  }

  /// Configure the TTS engine with default settings
  Future<void> _configureEngine() async {
    if (!kIsWeb && Platform.isAndroid && _basicInitComplete) {
      try {
        _log.fine('TtsService._init retrieve default engine');
        // Use PlatformChannelGuard to prevent ANR with circuit breaker protection
        var defaultEngine = await PlatformChannelGuard.execute<String?>(
          'flutter_tts.getDefaultEngine',
          () async => await _tts.getDefaultEngine as String?,
          timeout: const Duration(seconds: 5),
          fallbackValue: null,
        );
        
        if (defaultEngine is String && _currentEngine != defaultEngine) {
          _currentEngine = defaultEngine;
          _log.info('TtsService._init set default engine to $defaultEngine');
          // Use PlatformChannelGuard to prevent ANR with circuit breaker protection
          await PlatformChannelGuard.execute<void>(
            'flutter_tts.setEngine',
            () => _tts.setEngine(defaultEngine),
            timeout: const Duration(seconds: 5),
          );
          _log.fine('TtsService._init default engine set');
        }
      } catch (e) {
        _log.warning('Failed to update engine: $e');
        // Continue with existing engine settings
      }
    }
  }

  Future<void> _updateVoice(Locale locale) async {
    if (!_basicInitComplete) {
      _log.warning('_updateVoice called but TTS not initialized. Voice update skipped.');
      return;
    }
    
    try {
      if (isVoiceSelectable && _voices.isNotEmpty) {
        Voice voice = _voices
                .firstWhereOrNull((v) => v == I<Settings>().getVoice(locale)) ??
            (await defaultVoice(locale))!;
        await _tts.setVoice({'name': voice.name, 'locale': voice.idiom});
      } else {
        var idiom = await _availableLang(locale);
        final isAvailable = await _tts.isLanguageAvailable(idiom).timeout(TimeoutConstants.standardTimeout);
        if (isAvailable) {
          await _tts.setLanguage(idiom).timeout(TimeoutConstants.standardTimeout);
        }
      }
    } catch (e) {
      _log.warning('Failed to update voice: $e');
      // Continue with existing voice settings
    }
  }

  Future<void> _speakNextChunk() async {
    assert(_chunks.isNotEmpty);
    if (!_basicInitComplete) {
      _log.warning('TTS not initialized, cancelling speech');
      _notify(errorHandlers);
      return;
    }

    try {
      final chunk = _chunks.first;
      I<TranscriptionCubit>()
          .flash(Transcription(chunk, mode: TranscriptionMode.caption));
      final rate = Settings().getDouble(Settings.SPEECH_SPEED) ?? 0.5;
      final volume = Settings().getDouble(Settings.SPEECH_VOLUME) ?? 1.0;
      
      await _tts.setSpeechRate(rate);
      await _tts.setVolume(volume);
      _log.fine('TtsService._speakNextChunk: $chunk');
      final result = await _tts.speak(chunk);
      _log.fine('TtsService._speakNextChunk result: $result');
    } catch (e) {
      _log.warning('Failed to speak chunk: $e');
      _notify(errorHandlers);
    }
  }

  Future<String> _availableLang(Locale intended) async {
    var available = await _intendedLang(intended);
    if (available == null) {
      _messageLanguageNotAvailable(intended.toString());
      available = await _intendedLang(L10n.current.locale);
    }
    available ??= 'en';
    return available;
  }

  Future<String?> _intendedLang(Locale intended) async {
    if (!_basicInitComplete) return null;
    
    try {
      var lang = intended.languageCode;
      var ctry = intended.countryCode;
      if (ctry != null) {
        final isAvailable = await _tts.isLanguageAvailable('$lang-$ctry').timeout(TimeoutConstants.standardTimeout);
        if (isAvailable) {
          return '$lang-$ctry';
        }
        if (lang == 'zh') lang = _chineseLang(ctry);
      }
      final isLangAvailable = await _tts.isLanguageAvailable(lang).timeout(TimeoutConstants.standardTimeout);
      if (isLangAvailable) return lang;
      
      List<dynamic> locales = await _tts.getLanguages.timeout(TimeoutConstants.standardTimeout);
      final alternative = locales.firstWhereOrNull(
          (locale) => locale is String && locale.startsWith(lang));
      return alternative;
    } catch (e) {
      _log.warning('Failed to check intended language: $e');
      return null;
    }
  }

  bool get isVoiceSelectable {
    return kIsWeb &&
        [TargetPlatform.windows, TargetPlatform.macOS]
            .contains(defaultTargetPlatform);
  }

  Future<Voice?> defaultVoice(Locale locale) async {
    if (_voices.isEmpty) return null; // RETURN
    final lang = await _availableLang(locale);
    return _voices.firstWhereOrNull(
            (v) => RegExp('^$lang(-|\$)').hasMatch(v.idiom)) ??
        _voices
            .firstWhereOrNull((v) => RegExp('^$lang(-|\$)').hasMatch(v.name)) ??
        _voices.first;
  }

  void _messageLanguageNotAvailable(String locale) {
    final ctx = outerNavigatorKey.currentContext; // basic BuildContext
    if (ctx != null && LocaleNames.of(ctx) != null) {
      MessageService().warn(L10n.current.t8('Speech.languageNotAvailable',
          [localeNameOf(ctx, locale.toString())]));
    }
  }

  String _chineseLang(String ctry) {
    switch (ctry) {
      case 'HK':
        return 'yue';
      default: // CN, TW
        return 'cmn';
    }
  }
}
