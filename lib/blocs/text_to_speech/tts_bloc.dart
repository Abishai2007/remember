import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/text_to_speech/tts.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/blocs/text_to_speech/tts_controller.dart';
import 'package:repository/repository.dart';

import '../blocs.dart';

class Pending {
  final EngineState trigger;
  final TtsEvent event;

  Pending(this.trigger, this.event);
}

class TtsBloc extends Bloc<TtsEvent, TtsState> {
  final AccountsBloc accountsBloc;
  final TtsController _controller = TtsController();
  Pending? _pending;

  TtsBloc({required this.accountsBloc}) : super(TtsOff()) {
    _controller.stream.listen((engineState) {
      if (_pending != null && _pending!.trigger == engineState) {
        add(_pending!.event);
        _pending = null;
      }
    });
  }

  @override
  Stream<TtsState> mapEventToState(TtsEvent event) async* {
    if (event is TtsStarted) {
      yield* _mapTtsStartedToState(event);
    } else if (event is TtsStopped) {
      yield* _mapTtsStoppedToState();
    } else if (event is TtsPaused) {
      yield* _mapTtsPausedToState();
    } else if (event is TtsResumed) {
      yield* _mapTtsResumedToState(event);
    } else if (event is TtsSkipped) {
      yield* _mapTtsSkippedToState(event);
    } else if (event is TtsFailed) {
      yield* _mapTtsFailedToState(event);
    }
  }

  Stream<TtsState> _mapTtsStartedToState(TtsStarted event) async* {
    yield TtsOn(
      verses: event.verses,
      index: event.index,
      status: Progress.RUN,
    );
    _speak(event.verses, event.index);
  }

  Stream<TtsState> _mapTtsStoppedToState() async* {
    yield TtsOff();
    _controller.stop();
  }

  Stream<TtsState> _mapTtsPausedToState() async* {
    if (state is TtsOn) {
      yield (state as TtsOn).copyWith(status: Progress.PAUSE);
      _controller.stop();
    }
  }

  Stream<TtsState> _mapTtsResumedToState(TtsResumed event) async* {
    final _state = state;
    if (_state is TtsOn) {
      final index = event.index ?? _state.index;
      yield _state.copyWith(status: Progress.RUN, index: index);
      _speak(_state.verses, index);
    }
  }

  void _speak(List<Verse> verses, int index) async {
    final next = await _nextIndex(verses.length, index);
    if (next >= 0) {
      _pending = Pending(EngineState.completed, TtsResumed(next));
    } else {
      _pending = Pending(EngineState.completed, TtsStopped());
    }
    _controller.speak(verses[index], _account);
  }

  Future<int> _nextIndex(int length, int index) async {
    final values = await Future.wait([
      Settings().loadBool(Settings.SPEECH_PLAYLIST, defaultValue: true),
      Settings().loadBool(Settings.SPEECH_REPEAT, defaultValue: false),
    ]);
    final playlist = values[0]!;
    final repeat = values[1]!;
    if(!playlist && repeat) return index;
    if(playlist)
      if(repeat) return (index + 1) % length;
      else if(index + 1 < length) return index + 1;
    return Future.value(-1);
  }

  Stream<TtsState> _mapTtsSkippedToState(TtsSkipped event) async* {
    final _state = state;
    if (_state is TtsOn) {
      final next = _state.index + event.offset;
      if (next >= 0 && next < _state.verses.length) {
        if(_state.status == Progress.RUN) {
          _pending = Pending(EngineState.cancelled, TtsResumed(next));
          _controller.stop();
        } else {
          yield _state.copyWith(index: next);
        }
      }
    }
  }

  Stream<TtsState> _mapTtsFailedToState(TtsFailed event) async* {
    yield TtsFailure(event.message);
  }

  Account get _account =>
      (accountsBloc.state as AccountsLoadSuccess).currentAccount!;
}
