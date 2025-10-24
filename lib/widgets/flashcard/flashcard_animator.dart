import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/widgets/animation/animation.dart';
import 'package:remem_me/util/anr_performance_monitor.dart';

import '../audio/audio.dart';
import '../widgets.dart';

enum Slip { upIn, downIn, upOut, downOut, leftOut, rightOut }

class FlashcardAnimator extends StatefulWidget {
  final FlashcardBloc bloc;

  const FlashcardAnimator({super.key, required this.bloc});

  @override
  State<StatefulWidget> createState() {
    return FlashcardAnimatorState();
  }
}

class FlashcardAnimatorState extends State<FlashcardAnimator>
    with TickerProviderStateMixin {
  static final _log = Logger('FlashcardAnimator');
  final _voiceRecorderKey = GlobalKey<VoiceRecorderState>();
  late AnimationController _flipController;
  late AnimationController _slipController;
  Slip _slip = Slip.downIn;

  // ANR Prevention: Animation coordination
  bool _isFlipAnimating = false;
  bool _isSlipAnimating = false;
  final List<VoidCallback> _animationQueue = [];

  // Animation queue management
  static const int _maxAnimationQueueSize = 10;
  DateTime? _lastFlipRequest;
  static const Duration _flipDebounceDuration = Duration(milliseconds: 150);

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _slipController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    final state = widget.bloc.state;
    if (state is FlashcardRun) {
      if (state.reverse) _flipController.value = 1.0;
      if (state.previous != null) {
        _slipController
          ..value = 1.0
          ..reverse();
      }
    }
  }

  @override
  void dispose() {
    // ANR Prevention: Clear animation queue on dispose
    _animationQueue.clear();
    _flipController.dispose();
    _slipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
        animation: _slipController,
        child: _buildCard(),
        builder: (BuildContext context, Widget? child) {
          return _slipper(child!);
        });
  }

  Widget _buildCard() {
    return BlocBuilder<FlashcardBloc, FlashcardState>(
        bloc: widget.bloc,
        buildWhen: (previous, current) {
          // Only rebuild if it's a different state type or important fields changed
          if (previous.runtimeType != current.runtimeType) return true;
          if (previous is! FlashcardRun || current is! FlashcardRun) return true;

          // Don't rebuild for hint-only changes - BlocSelector will handle that
          return previous.verse.id != current.verse.id ||
                 previous.index != current.index ||
                 previous.reverse != current.reverse ||
                 previous.flipping != current.flipping ||
                 previous.visible != current.visible ||
                 previous.revealLines != current.revealLines;
          // Note: explicitly NOT checking hinting field
        },
        builder: (ctx, state) {
          _log.fine('$runtimeType.build for $state');
          final run = state as FlashcardRun;
          return Flipper(
              animationController: _flipController,
              front: SkippedDismisser(
                  child: _buildFront(ctx, run, onTap: () => flip())),
              back: !run.quizzing
                  ? SkippedDismisser(
                      child: _buildBack(ctx, run, onTap: () => flip()))
                  : run.box == VerseBox.NEW
                      ? CommittedDismisser(
                          child: _buildBack(ctx, run, onTap: () => flip()))
                      : ReviewedDismisser(
                          child: _buildBack(ctx, run, onTap: () => flip())),
              onTap: () => flip());
        });
  }

  Widget _buildFront(BuildContext ctx, FlashcardRun state,
      {void Function()? onTap}) {
    return state.inverse
        ? FlashcardPassage(
            key: ValueKey('passage-${state.verse.id}'),
            run: state,
            onTap: onTap)
        : FlashcardReference(
            key: ValueKey('reference-${state.verse.id}'),
            run: state,
            bloc: widget.bloc,
            onTap: onTap,
            onLongPress: hint,
            onHint: hint,
            voiceRecorderKey: _voiceRecorderKey,
          );
  }

  Widget _buildBack(BuildContext ctx, FlashcardRun state,
      {void Function()? onTap}) {
    return state.inverse
        ? FlashcardReference(
            key: ValueKey('reference-${state.verse.id}'),
            run: state,
            bloc: widget.bloc,
            onTap: onTap)
        : FlashcardPassage(
            key: ValueKey('passage-${state.verse.id}'),
            run: state,
            onTap: onTap);
  }

  void flip() {
    // ANR Prevention: Debounce rapid flip requests
    final now = DateTime.now();
    if (_lastFlipRequest != null &&
        now.difference(_lastFlipRequest!) < _flipDebounceDuration) {
      _log.fine('Flip debounced to prevent rapid queueing');
      return;
    }
    _lastFlipRequest = now;

    // Check animation coordination
    if (_isFlipAnimating || _isSlipAnimating) {
      if (_animationQueue.length >= _maxAnimationQueueSize) {
        _log.warning('Animation queue full, dropping flip request');
        return;
      }
      _log.fine('Animation already in progress, queueing flip');
      _animationQueue.add(() => flip());
      return;
    }

    AnrPerformanceMonitor.monitorSync(
      'FlashcardAnimator.flip',
      () => _performFlip(),
      metadata: {'isReverse': (widget.bloc.state as FlashcardRun).reverse},
    );
  }

  void _performFlip() {
    _isFlipAnimating = true;

    // ignore: close_sinks
    if ((widget.bloc.state as FlashcardRun).reverse) {
      _flipController.reverse(from: 1.0).then((_) {
        _isFlipAnimating = false;
        widget.bloc.add(const LineRevealed(lines: 0));
        widget.bloc.add(FlipEnded());
        _processAnimationQueue();
      });
    } else {
      _flipController.forward().then((_) {
        _isFlipAnimating = false;
        widget.bloc.add(FlipEnded());
        _processAnimationQueue();
      });
    }
    widget.bloc.add(FlipStarted());
    final voiceBloc = BlocProvider.of<VoiceBloc>(context);
    if (voiceBloc.state.record == Status.active) voiceBloc.add(RecordStopped());
    if (voiceBloc.state.play == Status.active) voiceBloc.add(PlayStopped());
  }

  /// Process queued animations to prevent overlaps
  void _processAnimationQueue() {
    if (_animationQueue.isNotEmpty && !_isFlipAnimating && !_isSlipAnimating) {
      final nextAnimation = _animationQueue.removeAt(0);
      // Small delay to prevent rapid-fire animations
      Future.delayed(const Duration(milliseconds: 50), nextAnimation);
    }
  }

  void hint() {
    widget.bloc.add(FlashcardHinted());
  }

  void reset() {
    _flipController.reset();
  }

  void slipLeft(FutureOr Function(void) onValue) {
    _performSlip(Slip.leftOut, onValue);
  }

  void slipRight(FutureOr Function(void) onValue) {
    _performSlip(Slip.rightOut, onValue);
  }

  void slipUp(FutureOr Function(void) onValue) {
    _performSlip(Slip.upOut, onValue);
  }

  void slipDown(FutureOr Function(void) onValue) {
    _performSlip(Slip.downOut, onValue);
  }

  /// ANR Prevention: Coordinated slip animation
  void _performSlip(Slip slipDirection, FutureOr Function(void) onValue) {
    if (_isFlipAnimating || _isSlipAnimating) {
      _log.fine('Animation already in progress, queueing slip');
      _animationQueue.add(() => _performSlip(slipDirection, onValue));
      return;
    }

    AnrPerformanceMonitor.monitorSync(
      'FlashcardAnimator.slip',
      () => _executeSlip(slipDirection, onValue),
      metadata: {'direction': slipDirection.toString()},
    );
  }

  void _executeSlip(Slip slipDirection, FutureOr Function(void) onValue) {
    _isSlipAnimating = true;
    _slip = slipDirection;
    _slipController.forward().then((value) {
      _isSlipAnimating = false;
      onValue(value);
      _processAnimationQueue();
    });
  }

  Animation<double> get _slipProgress {
    switch (_slip) {
      case Slip.downIn:
      case Slip.upIn:
        return Tween(
          begin: 0.0,
          end: 1.0,
        ).animate(
            CurvedAnimation(parent: _slipController, curve: Curves.easeInCirc));
      case Slip.upOut:
      case Slip.downOut:
      case Slip.leftOut:
      case Slip.rightOut:
        return Tween(
          begin: 0.0,
          end: 1.0,
        ).animate(
            CurvedAnimation(parent: _slipController, curve: Curves.easeOut));
    }
  }

  Widget _slipper(Widget child) {
    switch (_slip) {
      case Slip.downIn:
        return Opacity(
            opacity: 1.0 - _slipProgress.value * 0.8,
            child: Transform.translate(
              offset: Offset(0.0, -_slipProgress.value * 16.0),
              child: child,
            ));
      case Slip.upIn:
        return Opacity(
            opacity: 1.0 - _slipProgress.value * 0.8,
            child: Transform.translate(
              offset: Offset(0.0, _slipProgress.value * 16.0),
              child: child,
            ));
      case Slip.upOut:
        return Opacity(
            opacity: 1.0 - _slipProgress.value,
            child: Transform.translate(
              offset: Offset(0.0, -_slipProgress.value * 400.0),
              child: child,
            ));
      case Slip.downOut:
        return Opacity(
            opacity: 1.0 - _slipProgress.value,
            child: Transform.translate(
              offset: Offset(0.0, _slipProgress.value * 400.0),
              child: child,
            ));
      case Slip.leftOut:
        return Opacity(
            opacity: 1.0 - _slipProgress.value,
            child: Transform.translate(
              offset: Offset(-_slipProgress.value * 400.0, 0.0),
              child: child,
            ));
      case Slip.rightOut:
        return Opacity(
            opacity: 1.0 - _slipProgress.value,
            child: Transform.translate(
              offset: Offset(_slipProgress.value * 400.0, 0.0),
              child: child,
            ));
    }
  }
}
