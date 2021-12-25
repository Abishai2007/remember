import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/account_service.dart';
import 'package:remem_me/services/tts_service.dart';
import 'package:remem_me/services/verse_service.dart';

enum Speaking { started, paused, cancelled, completed }

class TtsController extends Cubit<Speaking> {
  final _stages = ['reference', 'passage', 'reference'];
  final _ttsKey = 'home';
  var _progress = -1;
  Verse? _verse;

  TtsController() : super(Speaking.completed) {
    TtsService().registerCompleteHandler(_ttsKey, () async {
      if (_progress + 1 == _stages.length) {
        await Future.delayed(const Duration(seconds: 1));
        emit(Speaking.completed);
      } else {
        _progress++;
        _speakCurrentStage();
      }
    });
    TtsService().registerCancelHandler(_ttsKey, () async {
      emit(Speaking.cancelled);
    });
  }

  void speakVerse(Verse verse) {
    _verse = verse;
    _progress = 0;
    emit(Speaking.started);
    _speakCurrentStage();
  }

  Future<void> stop() async {
    await TtsService().stop();
  }

  Future<void> _speakCurrentStage() async {
    if (_stages[_progress] == 'reference')
      await _speakRef();
    else if (_stages[_progress] == 'passage') await _speakPas();
  }

  Future<void> _speakRef() async {
    await TtsService().speakText(
      _ttsKey,
      VerseService().spokenRef(_verse!.reference),
      AccountService().current.referenceLanguage(),
    );
    print('Speak ref ${_verse!.reference}');
  }

  Future<void> _speakPas() async {
    await TtsService().speakText(
      _ttsKey,
      _verse!.passage,
      AccountService().current.language,
    );
    print('Speak pas ${_verse!.reference}');
  }

}
