import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:remem_me/widgets/settings/setting_number.dart';
import 'package:repository/repository.dart';

import '../../theme.dart';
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

  bool get _captions => _settings.getBool(Settings.SPEECH_CAPTIONS) ?? false;

  bool get _script => _settings.getBool(Settings.SPEECH_SCRIPT) ?? true;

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
                      _buildSpeed(),
                      _buildPause(context),
                      _buildVolume(),
                      const SizedBox(height: 8.0),
                      _buildControl(ctx),
                      const SizedBox(height: 16.0),
                      _buildTransription(ctx),
                    ]);
              })),
    );
  }

  Widget _buildSpeed() {
    return SettingSlider(
        value: _settings.getDouble(Settings.SPEECH_SPEED) ?? 0.5,
        onChanged: (result) async {
          await _settings.putDouble(Settings.SPEECH_SPEED, result);
          setState(() {});
        },
        icon: Icons.speed_rounded,
        l10nKey: 'Setting.speech.rate',
        min: 0.0,
        max: 1.0,
        divisions: 10);
  }

  Widget _buildPause(BuildContext context) {
    return SettingNumber(
        value: _settings.getDouble(Settings.SPEECH_PAUSE) ?? 2.0,
        onChanged: (result) async {
          await _settings.putDouble(Settings.SPEECH_PAUSE, result);
          setState(() {});
        },
        icon: Icons.pause_presentation_rounded,
        l10nKey: 'Setting.speech.pause',
        suffix: Text(L10n.of(context).t8('Setting.speech.seconds')),
        min: 0.0,
        max: 3600.0);
  }

  Widget _buildVolume() {
    return SettingSlider(
        value: _settings.getDouble(Settings.SPEECH_VOLUME) ?? 1.0,
        onChanged: (result) async {
          await _settings.putDouble(Settings.SPEECH_VOLUME, result);
          setState(() {});
        },
        icon: Icons.volume_up_rounded,
        l10nKey: 'Setting.speech.volume',
        min: 0.0,
        max: 1.0,
        divisions: 10);
  }

  Widget _buildControl(BuildContext ctx) {
    return Row(children: [
      Tooltip(
          message: L10n.of(ctx).t8('Setting.speech.control'),
          child: const Icon(Icons.play_arrow_rounded)),
      Expanded(
          child: Row(mainAxisAlignment: MainAxisAlignment.start, children: [
        SettingButton(
            isSelected: _playlist,
            iconData: Icons.playlist_play_rounded,
            l10nKey: 'Speech.playlist',
            onPressed: () async {
              await _settings.putBool(Settings.SPEECH_PLAYLIST, !_playlist);
              setState(() {});
            }),
        SettingButton(
            isSelected: _repeat,
            iconData:
                _playlist ? Icons.repeat_rounded : Icons.repeat_one_rounded,
            l10nKey: 'Speech.repeat',
            onPressed: () async {
              await _settings.putBool(Settings.SPEECH_REPEAT, !_repeat);
              setState(() {});
            }),
        if (!kIsWeb && Platform.isIOS)
          SettingButton(
              isSelected: _musicOff,
              iconData: Icons.music_off_rounded,
              l10nKey: 'Speech.musicOff',
              onPressed: () async {
                await _settings.putBool(Settings.SPEECH_MUSIC_OFF, !_musicOff);
                setState(() {});
              }),
      ]))
    ]);
  }

  Widget _buildTransription(BuildContext ctx) {
    return Row(children: [
      Tooltip(
          message: L10n.of(ctx).t8('Setting.speech.transcription'),
          child: const Icon(Icons.subtitles_outlined)),
      Expanded(
          child: Row(mainAxisAlignment: MainAxisAlignment.start, children: [
        SettingButton(
            isSelected: _captions,
            iconData: Icons.short_text_rounded,
            l10nKey: 'Speech.captions',
            onPressed: () async {
              if (!_captions && _script) {
                await _settings.putBool(Settings.SPEECH_SCRIPT, false);
              }
              await _settings.putBool(Settings.SPEECH_CAPTIONS, !_captions);
              setState(() {});
            }),
        SettingButton(
            isSelected: _script,
            iconData: Icons.view_headline_rounded,
            l10nKey: 'Speech.script',
            onPressed: () async {
              if (!_script && _captions) {
                await _settings.putBool(Settings.SPEECH_CAPTIONS, false);
              }
              await _settings.putBool(Settings.SPEECH_SCRIPT, !_script);
              setState(() {});
            }),
      ]))
    ]);
  }
}
