import 'package:app_core/app_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/widgets/form/form.dart';
import 'package:repository/repository.dart';

class SettingNumber extends StatelessWidget {
  final double value;
  final void Function(double) onChanged;
  final IconData icon;
  final String l10nKey;
  final String settingKey;
  final Widget? suffix;
  final double? min;
  final double? max;

  const SettingNumber(
      {super.key,
      required this.value,
      required this.onChanged,
      required this.icon,
      required this.l10nKey,
      required this.settingKey,
        this.suffix,
      this.min,
      this.max});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Tooltip(message: L10n.of(context).t8(l10nKey), child: Icon(icon)),
      const SizedBox(width: 24.0),
      Expanded(
        child: TextFormField(
          initialValue: value.toString(),
          keyboardType: TextInputType.number,
          textAlign: TextAlign.end,
          onChanged: (value) {
            if (value.isNotEmpty) {
              var  num = double.parse(value);
              if (min != null && num < min!) num = min!;
              if (max != null && num > max!) num = max!;
              Settings().putDouble(settingKey, num);
              onChanged(num);
            }
          },
        ),
      ),
      if(suffix != null) suffix!,
      const SizedBox(width: 24.0),
    ]);
  }
}
