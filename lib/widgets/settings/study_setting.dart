import 'package:flutter/material.dart';
import 'package:app_core/app_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:repository/repository.dart';

import '../widgets.dart';

class StudySetting extends StatelessWidget {
  final bool isCollapsed;

  const StudySetting({super.key, this.isCollapsed = false});

  @override
  Widget build(BuildContext context) {
    final title = L10n.of(context).t8('Setting.study.title');
    action() => edit(context);
    return isCollapsed
        ? IconButton(
            tooltip: title,
            icon: const Icon(Icons.settings_rounded),
            onPressed: action,
          )
        : ListTile(
            leading: const Icon(Icons.school_rounded),
            title: Text(title),
            onTap: action,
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

class HintStateOption {
  const HintStateOption(this.hintTitle, this.icon);

  final String hintTitle;
  final Icon icon;
}

class _StudySettingFormState extends State<_StudySettingForm> {
  bool _speechOn = Settings().getBool(Settings.STUDY_SPEECH_ON) ?? true;
  bool _dictationOn = Settings().getBool(Settings.STUDY_DICTATION_ON) ?? true;
  bool _vibrationOn = Settings().getBool(Settings.STUDY_VIBRATION_ON) ?? true;
  int _puzzleSize = Settings().getInt(Settings.STUDY_PUZZLE_SIZE) ?? 5;
  final int _studyHint = Settings().getInt(Settings.STUDY_HINT_DEFAULT) ?? 0;
  final List<HintStateOption> _hintStateOptions = [
    HintStateOption(L10n.current.t8('Study.hint.placeHoldersAndInitials'),
        const Icon(Icons.format_underlined)),
    if (['zh', 'ja'].contains(L10n.current.locale.languageCode))
      HintStateOption(
          L10n.current.t8('Study.hint.initialsOnly'), const Icon(Icons.title)),
    HintStateOption(L10n.current.t8('Study.hint.placeHoldersOnly'),
        const Icon(Icons.minimize)),
    HintStateOption(
        L10n.current.t8('Study.hint.blankPage'), const Icon(Icons.crop_square)),
  ];
  late HintStateOption _initialHintState;

  double get _speed => Settings().getDouble(Settings.SPEECH_SPEED) ?? 0.5;

  double get _volume => Settings().getDouble(Settings.SPEECH_VOLUME) ?? 1.0;

  @override
  void initState() {
    super.initState();
    _initialHintState = _hintStateOptions[_studyHint];
  }

  @override
  Widget build(BuildContext ctx) {
    return Theme(
        data: Theme.of(ctx),
        child: Padding(
            padding: const EdgeInsets.all(16),
            child: ValueListenableBuilder<Box>(
                valueListenable: di<Settings>().listenable(keys: [
                  Settings.TIP_TOOLTIP_ON,
                ]),
                builder: (context, bx, wdg) {
                  return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(L10n.of(context).t8('Setting.study.title'),
                            style: Theme.of(ctx).textTheme.titleSmall),
                        if (Settings().getBool(Settings.TIP_TOOLTIP_ON) ??
                            true) ...[
                          const SizedBox(height: 8),
                          TipRow.tooltip()
                        ],
                        Row(children: [
                          Tooltip(
                              message:
                                  L10n.of(ctx).t8('Setting.study.defaultHint'),
                              child: const Icon(Icons.tips_and_updates)),
                          const Padding(padding: EdgeInsets.only(left: 40.0)),
                          Expanded(
                              child: DropdownButton<HintStateOption>(
                            value: _initialHintState,
                            items:
                                _hintStateOptions.map((HintStateOption hint) {
                              return DropdownMenuItem<HintStateOption>(
                                value: hint,
                                child: Row(
                                  children: [
                                    hint.icon,
                                    const SizedBox(
                                      width: 10,
                                    ),
                                    Text(
                                      hint.hintTitle,
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (HintStateOption? newValue) {
                              final index = _hintStateOptions.indexWhere(
                                  (item) =>
                                      item.hintTitle == newValue!.hintTitle);
                              Settings()
                                  .putInt(Settings.STUDY_HINT_DEFAULT, index);
                              setState(() {
                                _initialHintState = _hintStateOptions[index];
                              });
                            },
                          ))
                        ]),
                        Row(children: [
                          Tooltip(
                              message:
                                  L10n.of(ctx).t8('Setting.study.puzzleSize'),
                              child: const Icon(Icons.extension_rounded)),
                          Expanded(
                              child: Slider(
                            value: _puzzleSize.toDouble(),
                            min: 3,
                            max: 12,
                            divisions: 9,
                            label: _puzzleSize.toString(),
                            onChanged: (double value) {
                              Settings().putInt(
                                  Settings.STUDY_PUZZLE_SIZE, value.round());
                              setState(() {
                                _puzzleSize = value.round();
                              });
                            },
                          )),
                        ]),
                        Row(children: [
                          Tooltip(
                              message:
                                  L10n.of(ctx).t8('Setting.speech.control'),
                              child: const Icon(Icons.audiotrack_rounded)),
                          Expanded(
                              child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                SettingButton(
                                    isSelected: _speechOn,
                                    iconData: Icons.volume_up_rounded,
                                    l10nKey: 'Study.speech',
                                    onPressed: () {
                                      Settings().putBool(
                                          Settings.STUDY_SPEECH_ON, !_speechOn);
                                      setState(() {
                                        _speechOn = !_speechOn;
                                      });
                                    }),
                                SettingButton(
                                    isSelected: _dictationOn,
                                    iconData: Icons.keyboard_voice_rounded,
                                    l10nKey: 'Study.dictation',
                                    onPressed: () {
                                      Settings().putBool(
                                          Settings.STUDY_DICTATION_ON,
                                          !_dictationOn);
                                      setState(() {
                                        _dictationOn = !_dictationOn;
                                      });
                                    }),
                                SettingButton(
                                    isSelected: _vibrationOn,
                                    iconData: Icons.vibration_rounded,
                                    l10nKey: 'Study.vibration',
                                    onPressed: () {
                                      Settings().putBool(
                                          Settings.STUDY_VIBRATION_ON,
                                          !_vibrationOn);
                                      setState(() {
                                        _vibrationOn = !_vibrationOn;
                                      });
                                    }),
                              ]))
                        ]),
                        SettingSlider(
                            value: _speed,
                            onChanged: (result) => setState(() => Settings()
                                .putDouble(Settings.SPEECH_SPEED, result)),
                            icon: Icons.speed_rounded,
                            l10nKey: 'Setting.speech.rate',
                            min: 0.0,
                            max: 1.0),
                        SettingSlider(
                            value: _volume,
                            onChanged: (result) => setState(() => Settings()
                                .putDouble(Settings.SPEECH_VOLUME, result)),
                            icon: Icons.volume_up_rounded,
                            l10nKey: 'Setting.speech.volume',
                            min: 0.0,
                            max: 1.0),
                      ]);
                })));
  }
}
