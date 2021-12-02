import 'package:flutter/material.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/widgets/settings/setting_button.dart';
import 'package:repository/repository.dart';

class SpeechSetting extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return IconButton(
      tooltip: L10n.of(ctx)!.t8('Speech.title'),
      icon: Icon(Icons.settings_rounded),
      onPressed: () => edit(ctx),
    );
  }

  Future<String?> edit(BuildContext ctx) {
    return showDialog<String>(
        context: ctx,
        builder: (BuildContext context) {
          return Dialog(child: _SpeechSettingForm());
        });
  }
}

class _SpeechSettingForm extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _SpeechSettingFormState();
  }
}

class _SpeechSettingFormState extends State<_SpeechSettingForm> {
  double _speed = 0.5;
  bool _playlist = true;
  bool _repeat = false;

  @override
  void initState() {
    final futures = [
      Settings().loadDouble(Settings.SPEECH_SPEED),
      Settings().loadBool(Settings.SPEECH_PLAYLIST),
      Settings().loadBool(Settings.SPEECH_REPEAT),
    ];
    Future.wait(futures).then((values) => setState(() {
          _speed = values[0] as double? ?? _speed;
          _playlist = values[1] as bool? ?? _playlist;
          _repeat = values[2] as bool? ?? _repeat;
        }));
    super.initState();
  }

  @override
  Widget build(BuildContext ctx) {
    return Padding(
        padding: EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Icon(Icons.speed_rounded),
            Expanded(
                child: Slider(
              value: _speed,
              min: 0.0,
              max: 1.0,
              divisions: 10,
              label: _speed.toString(),
              onChanged: (double value) async {
                final rounded = (value * 10).roundToDouble() / 10;
                await Settings().saveDouble(Settings.SPEECH_SPEED, rounded);
                setState(() {
                  _speed = rounded;
                });
              },
            )),
          ]),
          Row(children: [
            Icon(Icons.play_arrow_rounded),
            Expanded(
                child:
                    Row(mainAxisAlignment: MainAxisAlignment.start, children: [
              SettingButton(
                  isSelected: _playlist,
                  iconData: Icons.playlist_play_rounded,
                  l10nKey: 'Speech.playlist',
                  onPressed: () async {
                    await Settings()
                        .saveBool(Settings.SPEECH_PLAYLIST, !_playlist);
                    setState(() {
                      _playlist = !_playlist;
                    });
                  }),
              SettingButton(
                  isSelected: _repeat,
                  iconData: _playlist
                      ? Icons.repeat_rounded
                      : Icons.repeat_one_rounded,
                  l10nKey: 'Speech.repeat',
                  onPressed: () async {
                    await Settings().saveBool(Settings.SPEECH_REPEAT, !_repeat);
                    setState(() {
                      _repeat = !_repeat;
                    });
                  }),
            ]))
          ])
        ]));
  }
}
