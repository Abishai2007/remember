import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/cupertino.dart';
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
  @visibleForTesting
  var progress = -1;
  @visibleForTesting
  Verse? verse;
  @visibleForTesting
  Timer? silence;
  Speaking _cancelState = Speaking.cancelled;

  TtsController() : super(Speaking.completed) {
    di<TtsService>().registerCompleteHandler(_ttsKey, () async {
      _proceed();
    });
    di<TtsService>().registerCancelHandler(_ttsKey, () async {
      emit(_cancelState);
    });
  }

  @override
  void emit(Speaking state) {
    if ((di<Settings>().getBool(Settings.SPEECH_SCRIPT) ?? true) &&
        state != Speaking.started) {
      di<TranscriptionCubit>().clear(TranscriptionMode.script);
    }
    super.emit(state);
  }

  void _proceed() {
    _log.fine('proceed $progress of ${stages.length}');
    if (progress + 1 == stages.length) {
      emit(Speaking.completed);
    } else {
      progress++;
      speakCurrentStage(false);
    }
  }

  @visibleForTesting
  List<Stage> get stages {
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

  void speakVerse(Verse v) {
    final isResumed = state == Speaking.paused && verse?.id == v.id;
    if (!isResumed) {
      verse = v;
      progress = 0;
    }
    speakCurrentStage(isResumed);
    emit(Speaking.started);
  }

  Future<void> stop() async {
    if (silence != null) {
      silence!.cancel();
      silence = null;
      _log.fine('Silence cancelled');
      emit(Speaking.cancelled);
    } else {
      _cancelState = Speaking.cancelled;
      await di<TtsService>().stop();
    }
  }

  Future<void> pause() async {
    if (silence != null) {
      silence!.cancel();
      silence = null;
      _log.fine('Silence cancelled');
      emit(Speaking.paused);
    } else {
      _cancelState = Speaking.paused;
      await di<TtsService>().stop();
    }
  }

  @visibleForTesting
  void speakCurrentStage(bool isResumed) {
    switch (stages[progress]) {
      case Stage.reference:
        return speakReference(isResumed);
      case Stage.passage:
        return speakPassage(isResumed);
      case Stage.topic:
        return speakTopic(isResumed);
      case Stage.breather:
        return speakShortSilence(isResumed);
      case Stage.rest:
        return speakCustomSilence(isResumed);
      default:
        throw UnimplementedError();
    }
  }

  @visibleForTesting
  void speakReference(bool isResumed) {
    _log.fine('Speak reference ${verse!.reference}');
    di<VerseService>().spokenReference(verse!.reference).then((reference) => di<TtsService>().speakText(
      _ttsKey,
      reference,
      di<CurrentAccount>().langRef,
      isResumed: isResumed,
    ));
  }

  @visibleForTesting
  void speakPassage(bool isResumed) {
    if (di<Settings>().getBool(Settings.SPEECH_SCRIPT) ?? true) {
      di<TranscriptionCubit>().flash(
          Transcription(verse!.passage, mode: TranscriptionMode.script));
    }
    di<TtsService>().speakText(
      _ttsKey,
      verse!.passage,
      di<CurrentAccount>().language,
      isResumed: isResumed,
    );
    _log.fine('Speak passage ${verse!.reference}');
  }

  @visibleForTesting
  void speakTopic(bool isResumed) {
    if (verse!.topic?.isEmpty ?? true) {
      _proceed();
    } else {
      di<TtsService>().speakText(
        _ttsKey,
        verse!.topic!,
        di<CurrentAccount>().langRef,
        isResumed: isResumed,
      );
      _log.fine('Speak top ${verse!.topic}');
    }
  }

  @visibleForTesting
  void speakShortSilence(bool isResumed) {
    speakSilence(isResumed, 1.0);
  }

  @visibleForTesting
  void speakCustomSilence(bool isResumed) {
    speakSilence(
        isResumed, di<Settings>().getDouble(Settings.SPEECH_PAUSE) ?? 1.0);
  }

  @visibleForTesting
  void speakSilence(bool isResumed, double seconds) {
    if (isResumed) {
      _proceed();
    } else {
      _log.fine('Silence of $seconds s started');
      silence = Timer(Duration(seconds: seconds.toInt()), () {
        silence = null;
        _log.fine('Silence completed');
        _proceed();
      });
    }
  }
}
