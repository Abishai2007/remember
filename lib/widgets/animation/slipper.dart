import 'package:flutter/material.dart';
import 'dart:math';

class Slipper extends AnimatedWidget {
  final Widget child;

  const Slipper({
    Key? key,
    required AnimationController controller,
    required this.child,
  }) : super(key: key, listenable: controller);

  Animation<double> get _progress => listenable as Animation<double>;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: _progress.value * 2.0 * pi,
      child: child,
    );
  }
}
