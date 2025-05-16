import 'package:flutter/material.dart';

class ButtonRow extends StatelessWidget {
  final List<Widget> left;
  final List<Widget> center;
  final List<Widget> right;

  const ButtonRow({
    super.key,
    this.left = const [],
    this.center = const [],
    this.right = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Row(
        children: [
      Expanded(
          child: Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: left,
              ))),
      // Center section
      Align(
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: center,
          )),
      Expanded(
          child: Align(
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: right,
              ))),
    ]);
  }
}
