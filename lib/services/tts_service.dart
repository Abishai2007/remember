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
  Completer<FlutterTts>? _ttsCompleter;
  String _currentEngine = '';
  bool _isStopRequested = false;
  String? _speakingContext;  // Context that started the current utterance
  final completeHandlers = <MapEntry<String, Function>>[];
  final cancelHandlers = <MapEntry<String, Function>>[];
  final errorHandlers = <MapEntry<String, Function>>[];
  final interruptHandlers = <MapEntry<String, Future<void> Function()>>[];
  List<String> _chunks = const [];
  List<Voice> _voices = const [];

  // Initialization state tracking
  bool _basicInitComplete = false;  // Handlers set, ready for basic operations
  bool _engineInitComplete = false; // Engine configured, ready for speech
  Future<void>? _basicInitFuture;
  Future<void>? _engineInitFuture;
  bool _firstLanguageCheck = true;  // Suppress false warning on mobile web first check

  static final TtsService _instance = TtsService._internal();

  factory TtsService() {
    return _instance;
  }

  TtsService._internal();
  
  /// Thread-safe async getter for FlutterTts instance to prevent race conditions
  Future<FlutterTts> get tts async {
    if (_ttsCompleter == null) {
      _ttsCompleter = Completer<FlutterTts>();
      Future.microtask(() async {
        try {
          _log.fine('Creating FlutterTts instance');
          final instance = FlutterTts();
          _ttsCompleter!.complete(instance);
        } catch (e) {
          _log.warning('Failed to create FlutterTts instance: $e');
          _ttsCompleter!.completeError(e);
          _ttsCompleter = null; // Reset to allow retry on next access
        }
      });
    }
    return _ttsCompleter!.future;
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
      await _setupEventHandlers();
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
  Future<void> _setupEventHandlers() async {
    final ttsInstance = await tts;
    ttsInstance.setCompletionHandler(() {
      I<TranscriptionCubit>().clear(TranscriptionMode.caption);
      if (_isStopRequested) {
        _notify(cancelHandlers);
      } else {
        if (_chunks.isNotEmpty) _chunks.removeAt(0);
        _chunks.isEmpty ? _notify(completeHandlers) : _speakNextChunk();
      }
    });
    ttsInstance.setCancelHandler(() {
      I<TranscriptionCubit>().clear(TranscriptionMode.caption);
      _notify(cancelHandlers);
    });
    ttsInstance.setErrorHandler((e) {
      _log.warning('TtsService error: $e');
      I<TranscriptionCubit>().clear(TranscriptionMode.caption);
      if(e == 'interrupted' || e == 'canceled') {
        // Web platform fires 'interrupted' or 'canceled' instead of cancel event
        // Safari fires 'canceled' on synth.cancel(), treat it like a cancel
        _notify(cancelHandlers);
      } else if (kIsWeb && e == 'synthesis-failed') {
        // Web platform: synthesis-failed often means voice data not downloaded
        I<MessageService>().warn(L10n.current.t8('Speech.voiceNotInstalled'));
        _notify(errorHandlers);
      } else {
        I<MessageService>().warn(L10n.current.t8('Speech.ttsEngineError', [e.toString()]));
        _notify(errorHandlers);
      }
    });
    ttsInstance.setVoicesChangedHandler(() {
      _loadAvailableVoices();
    });
  }
  
  /// Initialize the TTS engine (potentially slow operation)
  /// This is where ANRs were happening before
  Future<void> _initializeTtsEngine() async {
    // Configure the TTS engine - this can be slow
    await _configureEngine();
    
    // Set speech completion behavior
    // On web (especially iOS Safari), awaitSpeakCompletion causes hang because
    // Safari doesn't fire onEnd event on first speak. Completion still works via callbacks.
    if (!kIsWeb) {
      await (await tts).awaitSpeakCompletion(true);
    }
    
    // Load available voices
    await _loadAvailableVoices();
  }

  /// Load available voices (async, non-blocking)
  Future<void> _loadAvailableVoices() async {
    if (isVoiceSelectable) {
      try {
        // Use PlatformChannelGuard to prevent ANR with circuit breaker protection
        final voices = await PlatformChannelGuard.execute<List<dynamic>?>(
          'flutter_tts.getVoices',
          () async => await (await tts).getVoices as List<dynamic>?,
          timeout: const Duration(seconds: 5),
          fallbackValue: [],
        );
        
        if (voices is List<dynamic>) {
          final validVoices = voices
              .where((item) =>
                  item is Map && item['name'] != null && item['locale'] != null)
              .toList();
          final totalCount = validVoices.length;

          _log.info('Voice filter DISABLED for testing - build Dec 26 v3');
          _voices = validVoices
              // Filter out uninstalled voices on Android (prevents error -7)
              // TEMPORARILY DISABLED - testing Windows web voice issue
              // .where((item) {
              //   final features = item['features'] as String?;
              //   return features == null || !features.contains('notInstalled');
              // })
              .map((item) => Voice(
                    name: item['name']!,
                    idiom: item['locale']!,
                    quality: item['quality'] as String?,            // Capture quality if available
                    gender: item['gender'] as String?,              // Capture gender if available
                    identifier: item['identifier'] as String?,       // Capture identifier if available
                    networkRequired: _parseBool(item['network_required']), // Capture for UI metadata (Online/Offline badge)
                    features: item['features'] as String?,          // Capture features (contains notInstalled flag)
                  ))
              .sorted((a, b) => a.idiom.compareTo(b.idiom) != 0
                  ? a.idiom.compareTo(b.idiom)
                  : a.name.compareTo(b.name))
              .toList();

          final filteredCount = totalCount - _voices.length;
          if (filteredCount > 0) {
            _log.fine('Loaded ${_voices.length} voices ($filteredCount uninstalled voices filtered out)');
          } else {
            _log.fine('Loaded ${_voices.length} voices');
          }
        }
      } catch (e) {
        _log.warning('Failed to update voices: $e');
      }
    }
  }

  /// Parse boolean from various formats returned by platform (string "0"/"1", bool, int)
  static bool? _parseBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is int) return value != 0;
    if (value is String) {
      if (value == '0' || value.toLowerCase() == 'false') return false;
      if (value == '1' || value.toLowerCase() == 'true') return true;
    }
    return null;
  }

  void _notify(List<MapEntry<String, Function>> handlers) {
    if (_speakingContext == null) return;
    handlers.where((item) => item.key == _speakingContext).forEach((item) => item.value());
  }

  @visibleForTesting
  Future<void> notifyInterruptAsync(
    List<MapEntry<String, Future<void> Function()>> handlers,
    String targetKey,
  ) async {
    final handlersToCall = handlers
        .where((item) => item.key == targetKey)
        .toList();
    for (final handler in handlersToCall) {
      // Timeout protects against handlers that never complete (platform issues)
      await Future.any([
        handler.value(),
        Future.delayed(const Duration(seconds: 2)),
      ]);
    }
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

  void registerInterruptHandler(String key, Future<void> Function() fn) {
    interruptHandlers.add(MapEntry(key, fn));
  }

  void unregisterHandlers(String key) {
    completeHandlers.removeWhere((h) => h.key == key);
    cancelHandlers.removeWhere((h) => h.key == key);
    errorHandlers.removeWhere((h) => h.key == key);
    interruptHandlers.removeWhere((h) => h.key == key);
  }

  Future<void> stop() async {
    await _ensureBasicInit();
    _isStopRequested = true;
    if (_basicInitComplete) {
      try {
        var result = await (await tts).stop();
        _log.fine('TtsService.stop result: $result');
      } catch (e) {
        _log.warning('TtsService.stop failed: $e');
      }
    }
  }

  Future<void> speakText(String key, String text, Locale locale,
      {bool isResumed = false, Voice? voice}) async {
    await _ensureBasicInit();

    // If switching contexts, notify the previous context to interrupt itself
    // Wait for handler to complete before changing context
    if (_speakingContext != null && _speakingContext != key && _basicInitComplete) {
      try {
        await notifyInterruptAsync(interruptHandlers, _speakingContext!);
      } catch (e) {
        _log.warning('Failed to interrupt previous context: $e');
      }
    }

    // Set speaking context for this utterance (safe after handlers complete)
    _speakingContext = key;
    
    if (!_basicInitComplete) {
      _log.warning('TTS not initialized, skipping speech request');
      I<MessageService>().warn(L10n.current.t8('Speech.notInitialized'));
      _notify(errorHandlers);
      return;
    }

    try {
      await _ensureEngineReady();
      if (locale.languageCode == 'he') text = TextUtil.removeVowels(text);
      _isStopRequested = false;
      await _configureEngine();
      if (voice != null) {
        await setVoice(voice);
      } else {
        await _updateVoice(locale);
      }
      if (!isResumed || _chunks.isEmpty) _chunks = TextService().lines(text);
      await _speakNextChunk();
    } catch (e) {
      _log.warning('TtsService.speakText failed: $e');
      I<MessageService>().warn(L10n.current.t8('Speech.setupFailed', [e.toString()]));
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
        final ttsInstance = await tts;
        var defaultEngine = await PlatformChannelGuard.execute<String?>(
          'flutter_tts.getDefaultEngine',
          () async => await ttsInstance.getDefaultEngine as String?,
          timeout: const Duration(seconds: 5),
          fallbackValue: null,
        );
        
        if (defaultEngine is String && _currentEngine != defaultEngine) {
          if (_currentEngine.isEmpty) {
            // First time - just store the engine name, don't recreate instance
            // The TTS instance already uses the default engine on creation
            _currentEngine = defaultEngine;
            _log.info('TTS using default engine: $_currentEngine');
          } else {
            // Legitimate engine change - proceed with setEngine
            _currentEngine = defaultEngine;
            _log.info('TTS switching to engine: $_currentEngine');
            await PlatformChannelGuard.execute<void>(
              'flutter_tts.setEngine',
              () => ttsInstance.setEngine(defaultEngine),
              timeout: const Duration(seconds: 5),
            );
          }
        }
      } catch (e) {
        _log.warning('Failed to update engine: $e');
        // Continue with existing engine settings
      }
    }
  }

  /// Set a specific voice (used for voice preview and selection)
  Future<void> setVoice(Voice voice) async {
    if (!_basicInitComplete) {
      _log.warning('setVoice called but TTS not initialized. Voice update skipped.');
      return;
    }

    try {
      final ttsInstance = await tts;
      await ttsInstance.setVoice({'name': voice.name, 'locale': voice.idiom});
    } catch (e) {
      _log.warning('Failed to set voice: $e');
    }
  }

  Future<void> _updateVoice(Locale locale) async {
    if (!_basicInitComplete) {
      _log.warning('_updateVoice called but TTS not initialized. Voice update skipped.');
      return;
    }

    try {
      final ttsInstance = await tts;
      _log.info('_updateVoice: locale=$locale, isVoiceSelectable=$isVoiceSelectable, voices=${_voices.length}');
      if (isVoiceSelectable && _voices.isNotEmpty) {
        final savedVoice = I<Settings>().getVoice(locale);
        _log.info('_updateVoice: savedVoice=$savedVoice');
        Voice voice = _voices
                .firstWhereOrNull((v) => v == savedVoice) ??
            (await defaultVoice(locale))!;
        _log.info('_updateVoice: selectedVoice=${voice.name} / ${voice.idiom}');
        await ttsInstance.setVoice({'name': voice.name, 'locale': voice.idiom});
      } else {
        var idiom = await _availableLang(locale);
        _log.info('_updateVoice: using setLanguage with idiom=$idiom');
        final isAvailable = await ttsInstance.isLanguageAvailable(idiom).timeout(TimeoutConstants.standardTimeout);
        if (isAvailable) {
          await ttsInstance.setLanguage(idiom).timeout(TimeoutConstants.standardTimeout);
        }
      }
    } catch (e) {
      _log.warning('Failed to update voice: $e');
      // Continue with existing voice settings
    }
  }

  Future<void> _speakNextChunk() async {
    assert(_chunks.isNotEmpty);

    try {
      final chunk = _chunks.first;
      final ttsInstance = await tts;
      I<TranscriptionCubit>()
          .flash(Transcription(chunk, mode: TranscriptionMode.caption));
      final rate = Settings().getDouble(Settings.SPEECH_SPEED) ?? 0.5;
      final volume = Settings().getDouble(Settings.SPEECH_VOLUME) ?? 1.0;
      
      await ttsInstance.setSpeechRate(rate);
      await ttsInstance.setVolume(volume);
      _log.fine('TtsService._speakNextChunk: $chunk');
      final result = await ttsInstance.speak(chunk);
      _log.fine('TtsService._speakNextChunk result: $result');
    } catch (e) {
      _log.warning('Failed to speak chunk: $e');
      I<MessageService>().warn(L10n.current.t8('Speech.playbackFailed', [e.toString()]));
      _notify(errorHandlers);
    }
  }

  Future<String> _availableLang(Locale intended) async {
    var available = await _intendedLang(intended);
    _log.info('_availableLang: intended=$intended, _intendedLang result=$available');
    if (available == null) {
      // On mobile web, suppress warning on first check (likely false positive due to async voice loading)
      if (isVoiceSelectable || !_firstLanguageCheck) {
        _messageLanguageNotAvailable(intended.toString());
      }
      _firstLanguageCheck = false;
      _log.info('_availableLang: falling back to L10n.current.locale=${L10n.current.locale}');
      available = await _intendedLang(L10n.current.locale);
    }
    available ??= 'en';
    _log.info('_availableLang: final result=$available');
    return available;
  }

  Future<String?> _intendedLang(Locale intended) async {
    if (!_basicInitComplete) return null;
    
    try {
      final ttsInstance = await tts;
      var lang = intended.languageCode;
      var ctry = intended.countryCode;
      if (ctry != null) {
        final isAvailable = await ttsInstance.isLanguageAvailable('$lang-$ctry').timeout(TimeoutConstants.standardTimeout);
        if (isAvailable) {
          return '$lang-$ctry';
        }
        if (lang == 'zh') lang = _chineseLang(ctry);
      }
      final isLangAvailable = await ttsInstance.isLanguageAvailable(lang).timeout(TimeoutConstants.standardTimeout);
      if (isLangAvailable) return lang;
      
      List<dynamic> locales = await ttsInstance.getLanguages.timeout(TimeoutConstants.standardTimeout);
      final alternative = locales.firstWhereOrNull(
          (locale) => locale is String && locale.startsWith(lang));
      return alternative;
    } catch (e) {
      _log.warning('Failed to check intended language: $e');
      return null;
    }
  }

  /// Whether voice selection is available on this platform
  /// Enabled for native apps and desktop web (Windows/macOS)
  /// Mobile browsers list voices that may require additional downloads
  bool get isVoiceSelectable {
    return !kIsWeb ||
        [TargetPlatform.windows, TargetPlatform.macOS]
            .contains(defaultTargetPlatform);
  }

  Future<Voice?> defaultVoice(Locale locale) async {
    if (_voices.isEmpty) return null; // RETURN
    final lang = await _availableLang(locale);
    _log.info('defaultVoice: locale=$locale, lang=$lang');
    final byIdiom = _voices.firstWhereOrNull(
            (v) => RegExp('^$lang(-|\$)').hasMatch(v.idiom));
    if (byIdiom != null) {
      _log.info('defaultVoice: found by idiom: ${byIdiom.name} / ${byIdiom.idiom}');
      return byIdiom;
    }
    final byName = _voices.firstWhereOrNull((v) => RegExp('^$lang(-|\$)').hasMatch(v.name));
    if (byName != null) {
      _log.info('defaultVoice: found by name: ${byName.name} / ${byName.idiom}');
      return byName;
    }
    _log.info('defaultVoice: no match, using first: ${_voices.first.name} / ${_voices.first.idiom}');
    return _voices.first;
  }

  void _messageLanguageNotAvailable(String locale) {
    final ctx = outerNavigatorKey.currentContext; // basic BuildContext
    if (ctx != null && LocaleNames.of(ctx) != null) {
      I<MessageService>().warn(L10n.current.t8('Speech.languageNotAvailable',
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
