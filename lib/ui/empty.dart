
import 'package:flutter/material.dart';
import 'scaled_text.dart';

class Empty extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      child: ScaledText(
        "Start adding a verse...",
        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w500),
      ),
    );
  }
}