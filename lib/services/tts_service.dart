import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:repository/repository.dart';

enum EngineState { started, paused, cancelled, completed }

class TtsService {
  final _flutterTts = FlutterTts();
  bool _isStopRequested = false;
  String? _key;
  final completeHandlers = <MapEntry<String, Function>>[];
  final cancelHandlers = <MapEntry<String, Function>>[];

  static final TtsService _instance = TtsService._internal();

  factory TtsService() {
    return _instance;
  }

  TtsService._internal() {
    _flutterTts.awaitSpeakCompletion(true);
    _flutterTts.setCompletionHandler(() async {
      if (_isStopRequested) {
        cancelHandlers
            .where((item) => item.key == _key)
            .forEach((item) => item.value());
      } else {
        completeHandlers
            .where((item) => item.key == _key)
            .forEach((item) => item.value());
      }
    });
    _flutterTts.setCancelHandler(() async {
      cancelHandlers
          .where((item) => item.key == _key)
          .forEach((item) => item.value());
    });
  }

  void registerCompleteHandler(String key, Function fn) {
    completeHandlers.add(MapEntry(key, fn));
  }

  void registerCancelHandler(String key, Function fn) {
    cancelHandlers.add(MapEntry(key, fn));
  }

  Future<void> stop() async {
    _isStopRequested = true;
    var result = await _flutterTts.stop();
    print('Stop speaking $result');
  }

  Future<void> speakText(String key, String text, String locale) async {
    print('TtsService.speakText $key $text $locale');
    _isStopRequested = false;
    _key = key;
    final rate = Settings().getDouble(Settings.SPEECH_SPEED) ?? 0.5;
    _flutterTts.setSpeechRate(rate);
    await _setLanguage(locale);
    await _flutterTts.speak(text);
  }

  _setLanguage(String accountLocale) async {
    String lang;
    String? ctry;
    if (accountLocale.length > 2) {
      final parts = accountLocale.split(RegExp('_'));
      lang = parts[0];
      ctry = parts[1];
    } else {
      lang = accountLocale;
    }
    if (ctry != null && await _flutterTts.isLanguageAvailable('$lang-$ctry')) {
      await _flutterTts.setLanguage('$lang-$ctry');
    } else if (await (_flutterTts.isLanguageAvailable(lang))) {
      await _flutterTts.setLanguage(lang);
    } else {
      List<dynamic> locales = await _flutterTts.getLanguages;
      final alternative = locales.firstWhere(
          (locale) => locale is String && locale.startsWith(RegExp(lang)));
      if (alternative != null) {
        await _flutterTts.setLanguage(alternative);
      } else {
        await _flutterTts.setLanguage('en');
      }
    }
  }
}
