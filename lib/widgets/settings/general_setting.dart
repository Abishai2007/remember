import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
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
            color: AppTheme.appBar.colorScheme.onBackground,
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
          return Dialog(child: _GeneralSettingForm());
        });
  }
}

class _GeneralSettingForm extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _GeneralSettingFormState();
  }
}

class _GeneralSettingFormState extends State<_GeneralSettingForm> {
  double _scale = Settings().getDouble(Settings.ZOOM_SCALE_FACTOR) ?? 1.0;

  @override
  Widget build(BuildContext ctx) {
    return Theme(
      data: Theme.of(ctx),
      child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SettingSlider(
                value: _scale,
                onChanged: (result) {
                  setState(() {
                    _scale = result;
                  });
                  di.get<ZoomCubit>().reset();
                },
                icon: Icons.format_size_rounded,
                l10nKey: 'Setting.general.zoom',
                settingKey: Settings.ZOOM_SCALE_FACTOR,
                min: 0.8,
                max: 2.0),
          ])),
    );
  }
}
