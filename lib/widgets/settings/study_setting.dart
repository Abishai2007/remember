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

class _StudySettingFormState extends State<_StudySettingForm> {
  final Settings _settings = di<Settings>();

  bool get _initialsDefaultOn =>
      _settings.getBool(Settings.STUDY_INITIALS_DEFAULT) ?? true;

  bool get _placeholdersDefaultOn =>
      _settings.getBool(Settings.STUDY_PLACEHOLDERS_DEFAULT) ?? true;

  bool get _speechOn => _settings.getBool(Settings.STUDY_SPEECH_ON) ?? true;

  bool get _dictationOn =>
      _settings.getBool(Settings.STUDY_DICTATION_ON) ?? true;

  bool get _vibrationOn =>
      _settings.getBool(Settings.STUDY_VIBRATION_ON) ?? true;

  int get _puzzleSize => _settings.getInt(Settings.STUDY_PUZZLE_SIZE) ?? 5;

  double get _speed => _settings.getDouble(Settings.SPEECH_SPEED) ?? 0.5;

  double get _volume => _settings.getDouble(Settings.SPEECH_VOLUME) ?? 1.0;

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
                        const SizedBox(height: 8),
                        if (_settings.getBool(Settings.TIP_TOOLTIP_ON) ??
                            true) ...[
                          TipRow.tooltip()
                        ],
                        const SizedBox(height: 8),
                        _buildDefaultHint(ctx),
                        const SizedBox(height: 8),
                        _buildPuzzleSize(ctx),
                        const SizedBox(height: 8),
                        _buildSpeechControl(ctx),
                        const SizedBox(height: 8),
                        _buildSpeechSpeed(),
                        _buildSpeechVolume(),
                      ]);
                })));
  }

  Row _buildDefaultHint(BuildContext ctx) {
    return Row(children: [
                        Tooltip(
                            message:
                                L10n.of(ctx).t8('Setting.study.defaultHint'),
                            child: const Icon(Icons.tips_and_updates)),
                        Expanded(
                            child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                              SettingButton(
                                  isSelected: _initialsDefaultOn,
                                  iconData: Icons.title_rounded,
                                  l10nKey: 'Study.hint.initials',
                                  onPressed: () => setState(() {
                                        _settings.putBool(
                                            Settings.STUDY_INITIALS_DEFAULT,
                                            !_initialsDefaultOn);
                                      })),
                              SettingButton(
                                  isSelected: _placeholdersDefaultOn,
                                  iconData: Icons.minimize_rounded,
                                  l10nKey: 'Study.hint.placeholders',
                                  onPressed: () => setState(() {
                                        _settings.putBool(
                                            Settings
                                                .STUDY_PLACEHOLDERS_DEFAULT,
                                            !_placeholdersDefaultOn);
                                      })),
                            ]))
                      ]);
  }

  Row _buildPuzzleSize(BuildContext ctx) {
    return Row(children: [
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
                            setState(() {
                              _settings.putInt(
                                  Settings.STUDY_PUZZLE_SIZE, value.round());
                            });
                          },
                        )),
                      ]);
  }

  Row _buildSpeechControl(BuildContext ctx) {
    return Row(children: [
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
                                    setState(() {
                                      _settings.putBool(
                                          Settings.STUDY_SPEECH_ON,
                                          !_speechOn);
                                    });
                                  }),
                              SettingButton(
                                  isSelected: _dictationOn,
                                  iconData: Icons.keyboard_voice_rounded,
                                  l10nKey: 'Study.dictation',
                                  onPressed: () {
                                    setState(() {
                                      _settings.putBool(
                                          Settings.STUDY_DICTATION_ON,
                                          !_dictationOn);
                                    });
                                  }),
                              SettingButton(
                                  isSelected: _vibrationOn,
                                  iconData: Icons.vibration_rounded,
                                  l10nKey: 'Study.vibration',
                                  onPressed: () {
                                    setState(() {
                                      _settings.putBool(
                                          Settings.STUDY_VIBRATION_ON,
                                          !_vibrationOn);
                                    });
                                  }),
                            ]))
                      ]);
  }

  SettingSlider _buildSpeechSpeed() {
    return SettingSlider(
                          value: _speed,
                          onChanged: (result) => setState(() => _settings
                              .putDouble(Settings.SPEECH_SPEED, result)),
                          icon: Icons.speed_rounded,
                          l10nKey: 'Setting.speech.rate',
                          min: 0.0,
                          max: 1.0);
  }

  SettingSlider _buildSpeechVolume() {
    return SettingSlider(
                          value: _volume,
                          onChanged: (result) => setState(() => _settings
                              .putDouble(Settings.SPEECH_VOLUME, result)),
                          icon: Icons.volume_up_rounded,
                          l10nKey: 'Setting.speech.volume',
                          min: 0.0,
                          max: 1.0);
  }
}
