import 'dart:math';

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:repository/repository.dart';

import '../../blocs/blocs.dart';

abstract class AnimationControllerState<T extends StatefulWidget>
    extends State<T> with SingleTickerProviderStateMixin {
  AnimationControllerState(this.animationDuration);

  final Duration animationDuration;
  late final animationController =
      AnimationController(vsync: this, duration: animationDuration);

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }
}

class Shaker extends StatefulWidget {
  const Shaker({
    super.key,
    required this.child,
    this.shakeOffset = 8,
    this.shakeCount = 2,
    this.shakeDuration = const Duration(milliseconds: 300),
  });

  final Widget child;
  final double shakeOffset;
  final int shakeCount;
  final Duration shakeDuration;

  @override
  ShakerState createState() => ShakerState(shakeDuration);
}

class ShakerState extends AnimationControllerState<Shaker> {
  ShakerState(super.animationDuration);

  @override
  void initState() {
    super.initState();
    animationController.addStatusListener(_updateStatus);
    BlocProvider.of<StudyBloc>(context).feedback.listen((isCorrect) {
      if (!isCorrect &&
          (di<Settings>().getBool(Settings.STUDY_VIBRATION_ON) ?? true)) {
        shake();
        HapticFeedback.mediumImpact();
      }
    });
  }

  @override
  void dispose() {
    animationController.removeStatusListener(_updateStatus);
    super.dispose();
  }

  void _updateStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      animationController.reset();
    }
  }

  void shake() {
    animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    // 1. return an AnimatedBuilder
    return AnimatedBuilder(
      // 2. pass our custom animation as an argument
      animation: animationController,
      // 3. optimization: pass the given child as an argument
      child: widget.child,
      builder: (context, child) {
        final sineValue =
            sin(widget.shakeCount * 2 * pi * animationController.value);
        return Transform.translate(
          // 4. apply a translation as a function of the animation value
          offset: Offset(sineValue * widget.shakeOffset, 0),
          // 5. use the child widget
          child: child,
        );
      },
    );
  }
}
