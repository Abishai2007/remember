import 'package:flutter/material.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/widgets/settings/setting_button.dart';
import 'package:repository/repository.dart';

class StudySetting extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return IconButton(
      tooltip: L10n.of(ctx)!.t8('Study.title'),
      icon: Icon(Icons.settings_rounded),
      onPressed: () => edit(ctx),
    );
  }

  Future<String?> edit(BuildContext ctx) {
    return showDialog<String>(
        context: ctx,
        builder: (BuildContext context) {
          return Dialog(child: _StudySettingForm());
        });
  }
}

class _StudySettingForm extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _StudySettingFormState();
  }
}

class _StudySettingFormState extends State<_StudySettingForm> {
  bool _speechOn = true;
  int _puzzleSize = 5;

  @override
  void initState() {
    final futures = [
      Settings().loadBool(Settings.STUDY_SPEECH_ON),
      Settings().loadInt(Settings.STUDY_PUZZLE_SIZE),
    ];
    Future.wait(futures).then((values) => setState(() {
          _speechOn = values[0] as bool? ?? _speechOn;
          _puzzleSize = values[1] as int? ?? _puzzleSize;
        }));
    super.initState();
  }

  @override
  Widget build(BuildContext ctx) {
    return Theme(
        data: Theme.of(ctx),
        child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                Icon(Icons.play_arrow_rounded),
                Expanded(
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                      SettingButton(
                          isSelected: _speechOn,
                          iconData: Icons.volume_up_rounded,
                          l10nKey: 'Study.speech',
                          onPressed: () async {
                            await Settings()
                                .saveBool(Settings.STUDY_SPEECH_ON, !_speechOn);
                            setState(() {
                              _speechOn = !_speechOn;
                            });
                          }),
                    ]))
              ]),
              Row(children: [
                Icon(Icons.extension_rounded),
                Expanded(
                    child: Slider(
                  value: _puzzleSize.toDouble(),
                  min: 3,
                  max: 12,
                  divisions: 9,
                  label: _puzzleSize.toString(),
                  onChanged: (double value) async {
                    await Settings()
                        .saveInt(Settings.STUDY_PUZZLE_SIZE, value.round());
                    setState(() {
                      _puzzleSize = value.round();
                    });
                  },
                )),
              ]),
            ])));
  }
}
