import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:repository/repository.dart';

class SettingSpeechSpeed extends StatelessWidget {
  final double value;
  final void Function(double) onChanged;

  const SettingSpeechSpeed({Key? key, required this.value, required this.onChanged})
      : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return Row(children: [
      Tooltip(child: Icon(Icons.speed_rounded), message: L10n.of(ctx).t8('Setting.speech.speed')),
      Expanded(
          child: Slider(
        value: value,
        min: 0.0,
        max: 1.0,
        divisions: 10,
        label: value.toString(),
        onChanged: (double result) async {
          final rounded = (result * 10).roundToDouble() / 10;
          Settings().putDouble(Settings.SPEECH_SPEED, rounded);
          onChanged(rounded);
        },
      )),
    ]);
  }
}
