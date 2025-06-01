// Dropdown input widget
import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'input_common.dart';

class DropdownInput<T> extends StatelessWidget {
  final GlobalKey<FormFieldState>? fieldKey;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String l10nKey;
  final String? l10nKeySummary;
  final IconData? iconData;
  final T? initialValue;
  final bool? autofocus;
  final Map<T, String?> items;
  final FormFieldValidator<T>? validator;
  final FormFieldSetter<T>? onSaved;

  const DropdownInput(
      {super.key,
      this.fieldKey,
      this.keyboardType,
      this.inputFormatters,
      required this.l10nKey,
      this.l10nKeySummary,
      this.iconData,
      this.initialValue,
      this.autofocus,
      required this.items,
      this.validator,
      this.onSaved});

  @override
  Widget build(BuildContext ctx) {
    return DropdownButtonFormField<T>(
      key: fieldKey,
      decoration: DefaultInputDecoration(
        iconData: iconData,
        labelText: L10n.of(ctx).t8(l10nKey),
        helperText:
            l10nKeySummary != null ? L10n.of(ctx).t8(l10nKeySummary!) : '',
      ),
      value: initialValue,
      items: items.entries.map<DropdownMenuItem<T>>((entry) {
        return DropdownMenuItem<T>(
          value: entry.key,
          child: Text(entry.value!),
        );
      }).toList(),
      validator: validator,
      onSaved: onSaved,
      onChanged: (value) {},
    );
  }
}
