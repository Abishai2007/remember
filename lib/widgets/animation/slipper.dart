import 'package:flutter/material.dart';
import 'dart:math';

class Slipper extends AnimatedWidget {
  final Widget child;

  const Slipper({
    Key? key,
    required AnimationController controller,
    required this.child,
  }) : super(key: key, listenable: controller);

  Animation<double> get _progress => new Tween(
    begin: 0.0,
    end: 1.0,
  ).animate(new CurvedAnimation(
      parent: listenable as Animation<double>,
      curve: Curves.easeIn
  ));


  @override
  Widget build(BuildContext context) {
    return Opacity(
        opacity: 1.0 - _progress.value,
        child: Transform.translate(
          offset: Offset(0.0, _progress.value * 10.0),
          child: child,
        ));
  }
}
