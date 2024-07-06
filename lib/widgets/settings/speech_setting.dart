import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:app_core/app_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/widgets/settings/setting_number.dart';
import 'package:repository/repository.dart';

import '../../theme.dart';
import 'tip_row.dart';
import '../widgets.dart';

class SpeechSetting extends StatelessWidget {
  final bool isCollapsed;

  const SpeechSetting({super.key, this.isCollapsed = false});

  @override
  Widget build(BuildContext context) {
    final title = L10n.of(context).t8('Setting.speech.title');
    action() => edit(context);

    return isCollapsed
        ? IconButton(
            color: AppTheme.appBar.colorScheme.onSurface,
            tooltip: title,
            icon: const Icon(Icons.video_settings),
            onPressed: () => edit(context),
          )
        : ListTile(
            leading: const Icon(Icons.video_settings),
            title: Text(title),
            onTap: action,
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
  State<_SpeechSettingForm> createState() => _SpeechSettingFormState();
}

class _SpeechSettingFormState extends State<_SpeechSettingForm> {
  final Settings _settings = di<Settings>();

  bool get _playlist => _settings.getBool(Settings.SPEECH_PLAYLIST) ?? true;

  bool get _repeat => _settings.getBool(Settings.SPEECH_REPEAT) ?? false;

  bool get _musicOff => _settings.getBool(Settings.SPEECH_MUSIC_OFF) ?? true;

  bool get _subtitles => _settings.getBool(Settings.SPEECH_SUBTITLES) ?? true;

  bool get _script => _settings.getBool(Settings.SPEECH_SCRIPT) ?? false;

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
                      Text(L10n.of(context).t8('Setting.speech.title'),
                          style: Theme.of(ctx).textTheme.titleSmall),
                      if (_settings.getBool(Settings.TIP_TOOLTIP_ON) ??
                          true) ...[
                        const SizedBox(height: 8),
                        TipRow.tooltip()
                      ],
                      SettingSlider(
                          value:
                              _settings.getDouble(Settings.SPEECH_SPEED) ?? 0.5,
                          onChanged: (result) => setState(() {
                                _settings.putDouble(
                                    Settings.SPEECH_SPEED, result);
                              }),
                          icon: Icons.speed_rounded,
                          l10nKey: 'Setting.speech.rate',
                          min: 0.0,
                          max: 1.0),
                      SettingNumber(
                          value:
                              _settings.getDouble(Settings.SPEECH_PAUSE) ?? 2.0,
                          onChanged: (result) => setState(() {
                                _settings.putDouble(
                                    Settings.SPEECH_PAUSE, result);
                              }),
                          icon: Icons.pause_presentation_rounded,
                          l10nKey: 'Setting.speech.pause',
                          suffix: Text(
                              L10n.of(context).t8('Setting.speech.seconds')),
                          min: 0.0,
                          max: 3600.0),
                      SettingSlider(
                          value: _settings.getDouble(Settings.SPEECH_VOLUME) ??
                              1.0,
                          onChanged: (result) => setState(() {
                                _settings.putDouble(
                                    Settings.SPEECH_VOLUME, result);
                              }),
                          icon: Icons.volume_up_rounded,
                          l10nKey: 'Setting.speech.volume',
                          min: 0.0,
                          max: 1.0),
                      const SizedBox(height: 8.0),
                      Row(children: [
                        Tooltip(
                            message: L10n.of(ctx).t8('Setting.speech.control'),
                            child: const Icon(Icons.play_arrow_rounded)),
                        Expanded(
                            child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                              SettingButton(
                                  isSelected: _playlist,
                                  iconData: Icons.playlist_play_rounded,
                                  l10nKey: 'Speech.playlist',
                                  onPressed: () => setState(() {
                                        _settings.putBool(
                                            Settings.SPEECH_PLAYLIST,
                                            !_playlist);
                                      })),
                              SettingButton(
                                  isSelected: _repeat,
                                  iconData: _playlist
                                      ? Icons.repeat_rounded
                                      : Icons.repeat_one_rounded,
                                  l10nKey: 'Speech.repeat',
                                  onPressed: () => setState(() {
                                        _settings.putBool(
                                            Settings.SPEECH_REPEAT, !_repeat);
                                      })),
                              if (!kIsWeb && Platform.isIOS)
                                SettingButton(
                                    isSelected: _musicOff,
                                    iconData: Icons.music_off_rounded,
                                    l10nKey: 'Speech.musicOff',
                                    onPressed: () => setState(() {
                                          _settings.putBool(
                                              Settings.SPEECH_MUSIC_OFF,
                                              !_musicOff);
                                        })),
                            ]))
                      ]),
                      const SizedBox(height: 16.0),
                      Row(children: [
                        Tooltip(
                            message:
                                L10n.of(ctx).t8('Setting.speech.transcription'),
                            child: const Icon(Icons.subtitles_outlined)),
                        Expanded(
                            child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                              SettingButton(
                                  isSelected: _subtitles,
                                  iconData: Icons.short_text_rounded,
                                  l10nKey: 'Speech.subtitles',
                                  onPressed: () => setState(() {
                                        if (!_subtitles && _script) {
                                          _settings.putBool(
                                              Settings.SPEECH_SCRIPT, false);
                                        }
                                        _settings.putBool(
                                            Settings.SPEECH_SUBTITLES,
                                            !_subtitles);
                                      })),
                              SettingButton(
                                  isSelected: _script,
                                  iconData: Icons.subject_rounded,
                                  l10nKey: 'Speech.script',
                                  onPressed: () => setState(() {
                                        if (!_script && _subtitles) {
                                          _settings.putBool(
                                              Settings.SPEECH_SUBTITLES, false);
                                        }
                                        _settings.putBool(
                                            Settings.SPEECH_SCRIPT, !_script);
                                      })),
                            ]))
                      ]),
                      /*SettingMulti<Transcript>(
                          icon: Icons.subtitles_rounded,
                          l10nKey: 'Setting.speech.transcription',
                          options: const [
                            SettingOption<Transcript>(Transcript.none,
                                icon: Icons.subtitles_off_rounded,
                            l10nKey: 'Settings.off'),
                            SettingOption<Transcript>(
                              Transcript.chunk,
                              icon: Icons.short_text_rounded,
                              l10nKey: 'Speech.subtitles',
                            ),
                            SettingOption<Transcript>(Transcript.passage,
                                icon: Icons.subject_rounded,
                                l10nKey: 'Verse.passage'),
                          ],
                          selected: Transcript.values[di<Settings>()
                                  .getInt(Settings.SPEECH_TRANSCRIPT) ??
                              0],
                          onChanged: (value) => setState(() {
                                di<Settings>().putInt(
                                    Settings.SPEECH_TRANSCRIPT, value.index);
                              })),*/
                    ]);
              })),
    );
  }
}
