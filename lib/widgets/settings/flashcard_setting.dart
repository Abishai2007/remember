import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:repository/repository.dart';

import '../../theme.dart';
import '../widgets.dart';

class FlashcardSetting extends StatelessWidget {
  final bool isCollapsed;

  const FlashcardSetting({super.key, this.isCollapsed = false});

  @override
  Widget build(BuildContext context) {
    final title = L10n.of(context).t8('Flashcard.title');
    action() => edit(context);

    return isCollapsed
        ? IconButton(
            tooltip: L10n.of(context).t8('Flashcard.title'),
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => edit(context),
          )
        : ListTile(
            leading: SvgAsset('cards_outline',
                height: 20, color: AppTheme.appBar.colorScheme.onSurface),
            title: Text(title),
            onTap: action,
          );
  }

  Future<String?> edit(BuildContext ctx) {
    return showDialog<String>(
        context: ctx,
        builder: (BuildContext context) {
          return Dialog(child: _FlashcardSettingForm());
        });
  }
}

class _FlashcardSettingForm extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _FlashcardSettingFormState();
  }
}

class _FlashcardSettingFormState extends State<_FlashcardSettingForm> {
  @override
  Widget build(BuildContext ctx) {
    return Theme(
        data: Theme.of(ctx),
        child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SettingSlider(
                // todo: replace with flashcard settings
                value: Settings().getDouble(Settings.SPEECH_SPEED) ?? 0.5,
                onChanged: (result) async {
                  await Settings().putDouble(Settings.SPEECH_SPEED, result);
                  setState(() {});
                },
                icon: Icons.speed_rounded,
                l10nKey: 'Setting.speech.rate',
                min: 0.0,
                max: 1.0,
                divisions: 10,
              ),
            ])));
  }
}
