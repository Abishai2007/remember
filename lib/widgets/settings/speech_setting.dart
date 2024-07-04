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
  State<StatefulWidget> createState() {
    return _SpeechSettingFormState();
  }
}

class _SpeechSettingFormState extends State<_SpeechSettingForm> {
  double _speed = Settings().getDouble(Settings.SPEECH_SPEED) ?? 0.5;
  double _pause = Settings().getDouble(Settings.SPEECH_PAUSE) ?? 2.0;
  double _volume = Settings().getDouble(Settings.SPEECH_VOLUME) ?? 1.0;
  bool _playlist = Settings().getBool(Settings.SPEECH_PLAYLIST) ?? true;
  bool _repeat = Settings().getBool(Settings.SPEECH_REPEAT) ?? false;
  int _transcript = Settings().getInt(Settings.SPEECH_TRANSCRIPT) ?? Transcript.none.index;
  bool _musicOff = Settings().getBool(Settings.SPEECH_MUSIC_OFF) ?? true;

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
                    if (Settings().getBool(Settings.TIP_TOOLTIP_ON) ?? true)
                      ...[const SizedBox(height: 8), TipRow.tooltip()],
                    const SizedBox(height: 8),
                    SettingSlider(
                        value: _speed,
                        onChanged: (result) => setState(() => _speed = result),
                        icon: Icons.speed_rounded,
                        l10nKey: 'Setting.speech.rate',
                        settingKey: Settings.SPEECH_SPEED,
                        min: 0.0,
                        max: 1.0),
                    SettingNumber(
                        value: _pause,
                        onChanged: (result) => setState(() => _pause = result),
                        icon: Icons.pause_presentation_rounded,
                        l10nKey: 'Setting.speech.pause',
                        settingKey: Settings.SPEECH_PAUSE,
                        suffix: Text(L10n.of(context).t8('Setting.speech.seconds')),
                        min: 0.0,
                        max: 3600.0),
                    SettingSlider(
                        value: _volume,
                        onChanged: (result) => setState(() => _volume = result),
                        icon: Icons.volume_up_rounded,
                        l10nKey: 'Setting.speech.volume',
                        settingKey: Settings.SPEECH_VOLUME,
                        min: 0.0,
                        max: 1.0),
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
                                onPressed: () {
                                  Settings().putBool(
                                      Settings.SPEECH_PLAYLIST, !_playlist);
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
                                onPressed: () {
                                  Settings()
                                      .putBool(Settings.SPEECH_REPEAT, !_repeat);
                                  setState(() {
                                    _repeat = !_repeat;
                                  });
                                }),
                            /*SettingButton(
                                isSelected: _subtitles,
                                iconData: Icons.subtitles_rounded,
                                l10nKey: 'Speech.subtitles',
                                onPressed: () {
                                  Settings()
                                      .putBool(Settings.SPEECH_SUBTITLES, !_subtitles);
                                  setState(() {
                                    _subtitles = !_subtitles;
                                  });
                                }),*/
                            if (!kIsWeb && Platform.isIOS)
                              SettingButton(
                                  isSelected: _musicOff,
                                  iconData: Icons.music_off_rounded,
                                  l10nKey: 'Speech.musicOff',
                                  onPressed: () {
                                    Settings().putBool(
                                        Settings.SPEECH_MUSIC_OFF, !_musicOff);
                                    setState(() {
                                      _musicOff = !_musicOff;
                                    });
                                  }),
                          ]))
                    ])
                  ]);
            }
          )),
    );
  }
}
