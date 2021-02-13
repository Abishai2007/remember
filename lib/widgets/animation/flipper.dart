import 'dart:math';

import 'package:flutter/material.dart';

class Flipper extends StatefulWidget {
  final Widget front;
  final Widget back;
  final void Function() onTap;
  final AnimationController animationController;

  const Flipper(
      {Key key,
      @required this.animationController,
      @required this.front,
      @required this.back,
      this.onTap})
      : super(key: key);

  @override
  State<StatefulWidget> createState() => _FlipperState();
}

class _FlipperState extends State<Flipper> {
  Animation _animation;

  @override
  void initState() {
    super.initState();
    _animation = Tween(end: 1.0, begin: 0.0).animate(widget.animationController)
      ..addListener(() {
        setState(() {
          /* Trigger a rebuild */
        });
      });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Center(
        child: Transform(
          alignment: FractionalOffset.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.002)
            ..rotateY(pi * _animation.value),
          child: GestureDetector(
            onTap: widget.onTap,
            child: _animation.value <= 0.5
                ? widget.front
                : Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(pi),
                    child: widget.back,
                  ),
          ),
        ),
      ),
    );
  }
}
