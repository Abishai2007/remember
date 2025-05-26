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
      spacing: 8,
      children: [
        Expanded(
            child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: left,
        )),
        // Center section
        Row(
          spacing: 8,
          mainAxisAlignment: MainAxisAlignment.center,
          children: center,
        ),
        Expanded(
            child: Row(
          spacing: 8,
          mainAxisAlignment: MainAxisAlignment.start,
          children: right,
        )),
      ],
    );
  }
}
