import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/notification_service.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';

enum EngineState { started, paused, cancelled, completed }

class TtsController extends Cubit<EngineState> {
  final _flutterTts = FlutterTts();
  final _stages = ['reference', 'passage', 'reference'];
  var _progress = -1;
  Verse? _verse;
  Account? _account;
  bool _isStopRequested = false;

  TtsController() : super(EngineState.completed) {
    _flutterTts.setCompletionHandler(() async {
      if (_isStopRequested) {
        emit(EngineState.cancelled);
      } else if (_progress + 1 == _stages.length) {
        await Future.delayed(const Duration(seconds: 1));
        emit(EngineState.completed);
      } else {
        _progress++;
        _speakCurrentStage();
      }
    });
    _flutterTts.setCancelHandler(() async {
      if (_isStopRequested) {
        emit(EngineState.cancelled);
      }
    });
  }

  void speak(Verse verse, Account account) {
    _isStopRequested = false;
    _verse = verse;
    _account = account;
    _progress = 0;
    emit(EngineState.started);
    _speakCurrentStage();
  }

  Future<void> stop() async {
    _isStopRequested = true;
    var result = await _flutterTts.stop();
    print('Stop speaking $result');
  }

  Future<void> _speakCurrentStage() async {
    final rate = Settings().getDouble(Settings.SPEECH_SPEED) ?? 0.5;
    _flutterTts.setSpeechRate(rate);
    if (_stages[_progress] == 'reference') await _speakRef();
    else if (_stages[_progress] == 'passage') await _speakPas();
  }

  Future<void> _speakRef() async {
    await _setLanguage(_account!.referenceLanguage());
    await _flutterTts.speak(VerseService(_account).spokenRef(_verse!.reference));
    print('Speak ref ${_verse!.reference}');
  }

  Future<void> _speakPas() async {
    if (_account!.langRef != null) {
      await _setLanguage(_account!.language);
    }
    await _flutterTts.speak(_verse!.passage);
    print('Speak pas ${_verse!.reference}');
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
