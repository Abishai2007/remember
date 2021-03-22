import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n.dart';

class StringInput extends StatelessWidget {
  final TextInputType keyboardType;
  final List<TextInputFormatter> inputFormatters;
  final String l10nKey;
  final String l10nKeySummary;
  final IconData iconData;
  final List<String> autofillHints;
  final String initialValue;
  final bool autofocus;
  final FormFieldValidator<String> validator;
  final FormFieldSetter<String> onSaved;

  const StringInput(
      {Key key,
      this.keyboardType,
      this.inputFormatters,
      this.l10nKey,
      this.l10nKeySummary,
      this.iconData,
      this.autofillHints,
      this.initialValue,
      this.autofocus,
      this.validator,
      this.onSaved})
      : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return TextFormField(
      decoration: DefaultInputDecoration(
        iconData: iconData,
        labelText: L10ns.of(ctx).t8(l10nKey),
        helperText: L10ns.of(ctx).t8(l10nKeySummary),
      ),
      autofillHints: autofillHints,
      initialValue: initialValue ?? '',
      autofocus: autofocus ?? false,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      onSaved: ((value) => onSaved(value.isNotEmpty ? value : null)),
    );
  }
}

class IntegerInput extends StringInput {
  IntegerInput(
      {Key key,
      String l10nKey,
      String l10nKeySummary,
      IconData iconData,
      int initialValue,
      bool autofocus,
      FormFieldValidator<int> validator,
      FormFieldSetter<int> onSaved})
      : super(
            key: key,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            l10nKey: l10nKey,
            l10nKeySummary: l10nKeySummary,
            iconData: iconData,
            initialValue: initialValue == null || initialValue == 0 ? '' : initialValue.toString(),
            autofocus: autofocus,
            validator: validator != null
                ? (value) => validator(value.isNotEmpty ? int.parse(value) : 0)
                : null,
            onSaved: (value) =>
                onSaved(value != null && value.isNotEmpty ? int.parse(value) : 0));
}

class DecimalInput extends StringInput {
  DecimalInput(
      {Key key,
      String l10nKey,
      String l10nKeySummary,
      IconData iconData,
      double initialValue,
      bool autofocus,
      FormFieldValidator<double> validator,
      FormFieldSetter<double> onSaved})
      : super(
            key: key,
            keyboardType: TextInputType.number,
            l10nKey: l10nKey,
            l10nKeySummary: l10nKeySummary,
            iconData: iconData,
            initialValue: initialValue == null || initialValue == 0.0 ? '' : initialValue.toString(),
            autofocus: autofocus,
            validator: validator != null
                ? (value) =>
                    validator(value.isNotEmpty ? double.parse(value) : 0)
                : null,
            onSaved: (value) =>
                onSaved(value.isNotEmpty ? double.parse(value) : 0.0));
}

class DropdownInput<T> extends StatelessWidget {
  final TextInputType keyboardType;
  final List<TextInputFormatter> inputFormatters;
  final String l10nKey;
  final String l10nKeySummary;
  final IconData iconData;
  final T initialValue;
  final bool autofocus;
  final Map<T, String> items;
  final FormFieldValidator<T> validator;
  final FormFieldSetter<T> onSaved;

  const DropdownInput(
      {Key key,
      this.keyboardType,
      this.inputFormatters,
      this.l10nKey,
      this.l10nKeySummary,
      this.iconData,
      this.initialValue,
      this.autofocus,
      this.items,
      this.validator,
      this.onSaved})
      : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return DropdownButtonFormField<T>(
      decoration: DefaultInputDecoration(
        iconData: iconData,
        labelText: L10ns.of(ctx).t8(l10nKey),
        helperText: L10ns.of(ctx).t8(l10nKeySummary),
      ),
      value: initialValue,
      items: items.entries.map<DropdownMenuItem<T>>((entry) {
        return DropdownMenuItem<T>(
          value: entry.key,
          child: Text(entry.value),
        );
      }).toList(),
      onSaved: onSaved,
      onChanged: (value) {},
    );
  }
}

class DefaultInputDecoration extends InputDecoration {
  DefaultInputDecoration(
      {String labelText, String helperText, IconData iconData})
      : super(
            prefixIcon: Icon(iconData),
            isDense: true,
            filled: true,
            labelText: labelText,
            helperText: helperText,
            border: InputBorder.none);
}
