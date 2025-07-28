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

enum EngineState { started, paused, cancelled, completed }

class TtsService {
  static final _log = Logger('TtsService');
  final _flutterTts = FlutterTts();
  String _currentEngine = '';
  bool _isStopRequested = false;
  String? _key;
  final completeHandlers = <MapEntry<String, Function>>[];
  final cancelHandlers = <MapEntry<String, Function>>[];
  final errorHandlers = <MapEntry<String, Function>>[];
  List<String> _chunks = const [];
  List<Voice> _voices = const [];

  bool _isInitialized = false;
  Future<void>? _initFuture;

  static final TtsService _instance = TtsService._internal();

  factory TtsService() {
    return _instance;
  }

  TtsService._internal();
  
  Future<void> init() async {
    _initFuture ??= _performInit();
    return _initFuture!;
  }
  
  Future<void> _performInit() async {
    try {
      await _init();
      _isInitialized = true;
    } catch (e) {
      _log.warning('TTS initialization failed: $e');
      // Continue without TTS functionality
    }
  }

  Future<void> _init() async {
    await _updateEngine();
    await _flutterTts.awaitSpeakCompletion(true).timeout(TimeoutConstants.shortTimeout);
    _flutterTts.setCompletionHandler(() {
      I<TranscriptionCubit>().clear(TranscriptionMode.caption);
      if (_isStopRequested) {
        _notify(cancelHandlers);
      } else {
        if (_chunks.isNotEmpty) _chunks.removeAt(0);
        _chunks.isEmpty ? _notify(completeHandlers) : _speakNextChunk();
      }
    });
    _flutterTts.setCancelHandler(() {
      I<TranscriptionCubit>().clear(TranscriptionMode.caption);
      _notify(cancelHandlers);
    });
    _flutterTts.setErrorHandler((e) {
      _log.warning('TtsService error: $e');
      I<TranscriptionCubit>().clear(TranscriptionMode.caption);
      _notify(errorHandlers);
    });
    _updateVoices();
    _flutterTts.setVoicesChangedHandler(() {
      _updateVoices();
    });
  }

  Future<void> _updateVoices() async {
    if (isVoiceSelectable && _isInitialized) {
      try {
        final voices = await _flutterTts.getVoices.timeout(TimeoutConstants.shortTimeout);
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
    await init();
    _isStopRequested = true;
    if (_isInitialized) {
      try {
        var result = await _flutterTts.stop().timeout(TimeoutConstants.shortTimeout);
        _log.fine('TtsService.stop result: $result');
      } catch (e) {
        _log.warning('TtsService.stop failed: $e');
      }
    }
  }

  Future<void> speakText(String key, String text, Locale locale,
      {bool isResumed = false}) async {
    await init();
    
    if (!_isInitialized) {
      _log.warning('TTS not initialized, skipping speech request');
      _notify(errorHandlers);
      return;
    }

    try {
      if (locale.languageCode == 'he') text = TextService().removeVowels(text);
      _isStopRequested = false;
      _key = key;
      await _updateEngine();
      await _updateVoice(locale);
      if (!isResumed || _chunks.isEmpty) _chunks = TextService().lines(text);
      await _speakNextChunk();
    } catch (e) {
      _log.warning('TtsService.speakText failed: $e');
      _notify(errorHandlers);
    }
  }

  Iterable<Voice> get voices => _voices;

  Future<void> _updateEngine() async {
    if (!kIsWeb && Platform.isAndroid && _isInitialized) {
      try {
        _log.fine('TtsService._init retrieve default engine');
        var defaultEngine = await _flutterTts.getDefaultEngine.timeout(TimeoutConstants.shortTimeout);
        if (defaultEngine is String && _currentEngine != defaultEngine) {
          _currentEngine = defaultEngine;
          _log.info('TtsService._init set default engine to $defaultEngine');
          await _flutterTts.setEngine(defaultEngine).timeout(TimeoutConstants.shortTimeout);
          _log.fine('TtsService._init default engine set');
        }
      } catch (e) {
        _log.warning('Failed to update engine: $e');
        rethrow;
      }
    }
  }

  Future<void> _updateVoice(Locale locale) async {
    if (!_isInitialized) {
      _log.warning('_updateVoice called but TTS not initialized. Voice update skipped.');
      return;
    }
    
    try {
      if (isVoiceSelectable && _voices.isNotEmpty) {
        Voice voice = _voices
                .firstWhereOrNull((v) => v == I<Settings>().getVoice(locale)) ??
            (await defaultVoice(locale))!;
        await _flutterTts
            .setVoice({'name': voice.name, 'locale': voice.idiom})
            .timeout(TimeoutConstants.shortTimeout);
      } else {
        var idiom = await _availableLang(locale);
        final isAvailable = await _flutterTts.isLanguageAvailable(idiom).timeout(TimeoutConstants.shortTimeout);
        if (isAvailable) {
          await _flutterTts.setLanguage(idiom).timeout(TimeoutConstants.shortTimeout);
        }
      }
    } catch (e) {
      _log.warning('Failed to update voice: $e');
      rethrow;
    }
  }

  Future<void> _speakNextChunk() async {
    assert(_chunks.isNotEmpty);
    if (!_isInitialized) {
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
      
      await _flutterTts.setSpeechRate(rate).timeout(TimeoutConstants.shortTimeout);
      await _flutterTts.setVolume(volume).timeout(TimeoutConstants.shortTimeout);
      _log.fine('TtsService._speakNextChunk: $chunk');
      final result = await _flutterTts.speak(chunk).timeout(TimeoutConstants.shortTimeout);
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
    if (!_isInitialized) return null;
    
    try {
      var lang = intended.languageCode;
      var ctry = intended.countryCode;
      if (ctry != null) {
        final isAvailable = await _flutterTts.isLanguageAvailable('$lang-$ctry').timeout(TimeoutConstants.shortTimeout);
        if (isAvailable) {
          return '$lang-$ctry';
        }
        if (lang == 'zh') lang = _chineseLang(ctry);
      }
      final isLangAvailable = await _flutterTts.isLanguageAvailable(lang).timeout(TimeoutConstants.shortTimeout);
      if (isLangAvailable) return lang;
      
      List<dynamic> locales = await _flutterTts.getLanguages.timeout(TimeoutConstants.shortTimeout);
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
