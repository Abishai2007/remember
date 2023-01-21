import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/services/tts_service.dart';
import 'package:remem_me/services/verse_service.dart';

enum Speaking { started, paused, cancelled, completed }

class TtsController extends Cubit<Speaking> {
  final _ttsKey = 'home';
  var _progress = -1;
  Verse? _verse;

  TtsController() : super(Speaking.completed) {
    TtsService().registerCompleteHandler(_ttsKey, () async {
      if (_progress + 1 == _stages.length) {
        // await Future.delayed(const Duration(milliseconds: 500));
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

  List<String> get _stages {
    return [
      if (di.get<CurrentAccount>().topicPreferred) 'topic' else 'reference',
      'passage',
      if (di.get<CurrentAccount>().referenceIncluded) 'reference',
    ];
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
    switch (_stages[_progress]) {
      case 'reference':
        return _speakRef();
      case 'passage':
        return _speakPas();
      case 'topic':
        return _speakTop();
      default:
        throw UnimplementedError();
    }
  }

  Future<void> _speakRef() async {
    await TtsService().speakText(
      _ttsKey,
      VerseService().spokenReference(_verse!.reference),
      di.get<CurrentAccount>().langRef,
    );
    debugPrint('Speak ref ${_verse!.reference}');
  }

  Future<void> _speakPas() async {
    await TtsService().speakText(
      _ttsKey,
      VerseService()
          .spokenPassage(_verse!.passage, di.get<CurrentAccount>().language),
      di.get<CurrentAccount>().language,
    );
    debugPrint('Speak pas ${_verse!.reference}');
  }

  Future<void> _speakTop() async {
    await TtsService().speakText(
      _ttsKey,
      _verse!.topic ?? '',
      di.get<CurrentAccount>().langRef,
    );
    debugPrint('Speak top ${_verse!.topic}');
  }
}
