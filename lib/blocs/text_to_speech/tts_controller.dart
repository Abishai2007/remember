import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/blocs/transcription/transcription.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/tts_service.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';

enum Speaking { started, paused, cancelled, completed }

enum Stage { reference, topic, passage, breather, rest }

class TtsController extends Cubit<Speaking> {
  static final _log = Logger('TtsController');
  final _ttsKey = 'home';
  var _progress = -1;
  Verse? _verse;
  Timer? _silence;
  Speaking _cancelState = Speaking.cancelled;

  TtsController() : super(Speaking.completed) {
    TtsService().registerCompleteHandler(_ttsKey, () async {
      if (di<Settings>().getBool(Settings.SPEECH_SCRIPT) ?? true) {
        di<TranscriptionCubit>().clear(TranscriptionMode.script);
      }
      _proceed();
    });
    TtsService().registerCancelHandler(_ttsKey, () async {
      if (di<Settings>().getBool(Settings.SPEECH_SCRIPT) ?? true) {
        di<TranscriptionCubit>().clear(TranscriptionMode.script);
      }
      emit(_cancelState);
    });
  }

  void _proceed() {
    _log.fine('proceed $_progress of ${_stages.length}');
    if (_progress + 1 == _stages.length) {
      emit(Speaking.completed);
    } else {
      _progress++;
      _speakCurrentStage(false);
    }
  }

  List<Stage> get _stages {
    return [
      if (di<CurrentAccount>().topicPreferred) ...[
        Stage.topic,
        Stage.breather,
        Stage.reference,
      ] else ...[
        Stage.reference,
      ],
      Stage.breather,
      Stage.passage,
      if (di<CurrentAccount>().referenceIncluded) Stage.breather,
      if (di<CurrentAccount>().referenceIncluded) Stage.reference,
      Stage.rest,
    ];
  }

  void speakVerse(Verse verse) {
    final isResumed = state == Speaking.paused && _verse?.id == verse.id;
    if (!isResumed) {
      _verse = verse;
      _progress = 0;
    }
    _speakCurrentStage(isResumed);
    emit(Speaking.started);
  }

  Future<void> stop() async {
    if (_silence != null) {
      _silence!.cancel();
      _silence = null;
      _log.fine('Silence cancelled');
      emit(Speaking.cancelled);
    } else {
      _cancelState = Speaking.cancelled;
      await TtsService().stop();
    }
  }

  Future<void> pause() async {
    if (_silence != null) {
      _silence!.cancel();
      _silence = null;
      _log.fine('Silence cancelled');
      emit(Speaking.paused);
    } else {
      _cancelState = Speaking.paused;
      await TtsService().stop();
    }
  }

  void _speakCurrentStage(bool isResumed) {
    switch (_stages[_progress]) {
      case Stage.reference:
        return _speakReference(isResumed);
      case Stage.passage:
        return _speakPassage(isResumed);
      case Stage.topic:
        return _speakTopic(isResumed);
      case Stage.breather:
        return _speakShortSilence(isResumed);
      case Stage.rest:
        return _speakCustomSilence(isResumed);
      default:
        throw UnimplementedError();
    }
  }

  void _speakReference(bool isResumed) {
    TtsService().speakText(
      _ttsKey,
      VerseService().spokenReference(_verse!.reference),
      di<CurrentAccount>().langRef,
      isResumed: isResumed,
    );
    _log.fine('Speak reference ${_verse!.reference}');
  }

  void _speakPassage(bool isResumed) {
    if (di<Settings>().getBool(Settings.SPEECH_SCRIPT) ?? true) {
      di<TranscriptionCubit>().flash(
          Transcription(_verse!.passage, mode: TranscriptionMode.script));
    }
    TtsService().speakText(
      _ttsKey,
      _verse!.passage,
      di<CurrentAccount>().language,
      isResumed: isResumed,
    );
    _log.fine('Speak passage ${_verse!.reference}');
  }

  void _speakTopic(bool isResumed) {
    if (_verse!.topic?.isEmpty ?? true) {
      _proceed();
    } else {
      TtsService().speakText(
        _ttsKey,
        _verse!.topic!,
        di<CurrentAccount>().langRef,
        isResumed: isResumed,
      );
      _log.fine('Speak top ${_verse!.topic}');
    }
  }

  void _speakShortSilence(bool isResumed) {
    _speakSilence(isResumed, 1.0);
  }

  void _speakCustomSilence(bool isResumed) {
    _speakSilence(
        isResumed, di<Settings>().getDouble(Settings.SPEECH_PAUSE) ?? 1.0);
  }

  void _speakSilence(bool isResumed, double seconds) {
    if (isResumed) {
      _proceed();
    } else {
      _log.fine('Silence of $seconds s started');
      _silence = Timer(Duration(seconds: seconds.toInt()), () {
        _silence = null;
        _log.fine('Silence completed');
        _proceed();
      });
    }
  }
}
