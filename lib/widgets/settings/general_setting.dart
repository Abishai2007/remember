import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:remem_me/widgets/settings/tip_row.dart';
import 'package:repository/repository.dart';

import '../../theme.dart';
import '../widgets.dart';
import '../zoom/zoom.dart';

class GeneralSetting extends StatelessWidget {
  final bool isCollapsed;

  const GeneralSetting({super.key, this.isCollapsed = false});

  @override
  Widget build(BuildContext context) {
    final title = L10n.of(context).t8('Setting.general.title');
    action() => edit(context);

    return isCollapsed
        ? IconButton(
            color: AppTheme.appBar.colorScheme.onSurface,
            tooltip: title,
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => edit(context),
          )
        : ListTile(
            leading: const Icon(Icons.settings_rounded),
            title: Text(title),
            onTap: action,
          );
  }

  Future<String?> edit(BuildContext ctx) {
    return showDialog<String>(
        context: ctx,
        builder: (BuildContext context) {
          return Dialog(child: GeneralSettingForm());
        });
  }
}

@visibleForTesting
class GeneralSettingForm extends StatefulWidget {
  const GeneralSettingForm({super.key});

  @override
  State<StatefulWidget> createState() {
    return _GeneralSettingFormState();
  }
}

class _GeneralSettingFormState extends State<GeneralSettingForm> {
  final settings = di<Settings>();

  @override
  Widget build(BuildContext ctx) {
    return Theme(
      data: Theme.of(ctx),
      child: Padding(
          padding: const EdgeInsets.all(16),
          child: ValueListenableBuilder<Box>(
              valueListenable: di<Settings>().listenable(keys: [
                Settings.TIP_TOOLTIP_ON,
                Settings.TIP_VERSE_SELECT_ON,
                Settings.TIP_VERSES_RECOVER_ON,
              ]),
              builder: (context, bx, wdg) {
                final isTipsOn = (settings.getBool(Settings.TIP_TOOLTIP_ON) ??
                        true) &&
                    (settings.getBool(Settings.TIP_VERSE_SELECT_ON) ?? true) &&
                    (settings.getBool(Settings.TIP_VERSES_RECOVER_ON) ?? true);
                return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(L10n.of(context).t8('Setting.general.title'),
                          style: Theme.of(ctx).textTheme.titleSmall),
                      if (settings.getBool(Settings.TIP_TOOLTIP_ON) ?? true)
                        TipRow.tooltip(),
                      const SizedBox(height: 8),
                      SettingSlider(
                          value:
                              settings.getDouble(Settings.ZOOM_SCALE_FACTOR) ??
                                  1.0,
                          onChanged: (result) async {
                            await settings.putDouble(
                                Settings.ZOOM_SCALE_FACTOR, result);
                            di<ZoomCubit>().reset();
                            setState(() {});
                          },
                          icon: Icons.format_size_rounded,
                          l10nKey: 'Setting.general.zoom',
                          min: 0.8,
                          max: 2.0,
                          divisions: 12),
                      SettingSwitch(
                          value: isTipsOn,
                          onChanged: (result) {
                            settings.putBool(Settings.TIP_TOOLTIP_ON, result);
                            settings.putBool(
                                Settings.TIP_VERSE_SELECT_ON, result);
                            settings.putBool(
                                Settings.TIP_VERSES_RECOVER_ON, result);
                          },
                          icon: Icons.info_rounded,
                          l10nKey: 'Setting.general.tips')
                    ]);
              })),
    );
  }
}
