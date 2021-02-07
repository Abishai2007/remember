import 'dart:math';

import 'package:flutter/material.dart';

class Flipper extends StatefulWidget {
  final Widget front;
  final Widget back;
  final bool isFlipped;
  final void Function() onForward;
  final void Function() onReverse;

  const Flipper(
      {Key key,
      @required this.front,
      @required this.back,
      this.isFlipped = false,
      this.onForward,
      this.onReverse})
      : super(key: key);

  @override
  State<StatefulWidget> createState() => _FlipperState();
}

class _FlipperState extends State<Flipper> with SingleTickerProviderStateMixin {
  AnimationController _animationController;
  Animation _animation;
  AnimationStatus _animationStatus = AnimationStatus.dismissed;

  @override
  void initState() {
    super.initState();
    _animationController =
        AnimationController(vsync: this, duration: Duration(milliseconds: 400));
    _animation = Tween(end: 1.0, begin: 0.0).animate(_animationController)
      ..addListener(() {
        setState(() {});
      })
      ..addStatusListener((status) {
        _animationStatus = status;
      });
    if (widget.isFlipped) {
      _animationController.value = 1.0; // start from reverse
    }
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
            onTap: () {
              if (_animationStatus == AnimationStatus.dismissed) {
                _animationController.forward().then((_) => widget.onForward());
              } else {
                _animationController.reverse().then((_) => widget.onReverse());
              }
            },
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
