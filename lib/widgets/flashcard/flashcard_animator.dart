import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/voice/voice_bloc.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/widgets/animation/animation.dart';

import '../widgets.dart';

enum Slip { upIn, leftOut, rightOut }

class FlashcardAnimator extends StatefulWidget {
  FlashcardAnimator({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return FlashcardAnimatorState();
  }
}

class FlashcardAnimatorState extends State<FlashcardAnimator>
    with TickerProviderStateMixin {
  late AnimationController _flipController;
  late AnimationController _slipController;
  Slip _slip = Slip.upIn;
  String? _voicePath;

  @override
  void initState() {
    super.initState();
    _flipController =
        AnimationController(vsync: this, duration: Duration(milliseconds: 400));
    _slipController =
        AnimationController(vsync: this, duration: Duration(milliseconds: 400))
          ..value = 1.0
          ..reverse();
  }

  @override
  void dispose() {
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
    return BlocProvider<VoiceBloc>(
        create: (_) => VoiceBloc(),
        child:
            BlocBuilder<FlashcardBloc, FlashcardState>(builder: (ctx, state) {
          final run = state as FlashcardRun;
          if (run is MultiFlashcardRun) {
            if(!state.inverse) {
              BlocProvider.of<VoiceBloc>(ctx).add(RecordPrepared());
            }
            return Flipper(
                animationController: _flipController,
                front: SkippedDismisser(
                    child: _buildFront(ctx, run, onTap: () => flip())),
                back: ReviewedDismisser(
                  child: _buildBack(ctx, run, onTap: () => flip()),
                ),
                onTap: () => flip());
          } else {
            switch (run.box) {
              case Box.NEW:
                return CommittedDismisser(child: _buildBack(ctx, run));
              case Box.DUE:
                return ReviewedDismisser(child: _buildBack(ctx, run));
              default:
                return Flipper(
                    animationController: _flipController,
                    front: _buildFront(ctx, run, onTap: () => flip()),
                    back: _buildBack(ctx, run, onTap: () => flip()));
            }
          }
        }));
  }

  Widget _buildFront(BuildContext ctx, FlashcardRun state,
      {void Function()? onTap}) {
    return state.inverse
        ? FlashcardPassage(
            run: state,
            onTap: onTap,
          )
        : FlashcardReference(
            run: state,
            onTap: onTap,
            onRecord: (path) => setState(() => _voicePath = path));
  }

  Widget _buildBack(BuildContext ctx, FlashcardRun state,
      {void Function()? onTap}) {
    return state.inverse
        ? FlashcardReference(
            run: state,
            onTap: onTap,
            onRecord: (path) => setState(() => _voicePath = path))
        : FlashcardPassage(
            run: state,
            onTap: onTap,
          );
  }

  void flip() {
    if (_flipController.isAnimating) return;
    // ignore: close_sinks
    final bloc = BlocProvider.of<FlashcardBloc>(context);
    if ((bloc.state as FlashcardRun).reverse) {
      _flipController.reverse().then((_) {
        bloc.add(LineRevealed(lines: 0));
        bloc.add(FlipEnded());
        BlocProvider.of<VoiceBloc>(context).add(PlayPrepared());
      });
    } else {
      _flipController.forward().then((_) => bloc.add(FlipEnded()));
    }
    bloc.add(FlipStarted());
  }

  void reset() {
    _flipController.reset();
  }

  void slipLeft(FutureOr Function(void) onValue) {
    _slip = Slip.leftOut;
    _slipController.forward().then(onValue);
  }

  void slipRight(FutureOr Function(void) onValue) {
    _slip = Slip.rightOut;
    _slipController.forward().then(onValue);
  }

  Animation<double> get _slipProgress {
    switch (_slip) {
      case Slip.upIn:
        return Tween(
          begin: 0.0,
          end: 1.0,
        ).animate(
            new CurvedAnimation(parent: _slipController, curve: Curves.easeIn));
      case Slip.leftOut:
        return Tween(
          begin: 0.0,
          end: 1.0,
        ).animate(new CurvedAnimation(
            parent: _slipController, curve: Curves.easeOut));
      case Slip.rightOut:
        return Tween(
          begin: 0.0,
          end: 1.0,
        ).animate(new CurvedAnimation(
            parent: _slipController, curve: Curves.easeOut));
    }
  }

  Widget _slipper(Widget child) {
    switch (_slip) {
      case Slip.upIn:
        return Opacity(
            opacity: 1.0 - _slipProgress.value,
            child: Transform.translate(
              offset: Offset(0.0, _slipProgress.value * 10.0),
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
