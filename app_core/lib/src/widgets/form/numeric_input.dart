// Numeric input widgets
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'string_input.dart';

class IntegerInput extends StringInput {
  IntegerInput({
    super.key,
    super.fieldKey,
    required super.l10nKey,
    super.l10nKeySummary,
    super.iconData,
    bool signed = false,
    int? initialValue,
    super.autofocus,
    FormFieldValidator<int>? validator,
    FormFieldSetter<int>? onSaved,
    Function(int)? onFieldSubmitted,
  }) : super(
            keyboardType: TextInputType.numberWithOptions(signed: signed),
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                  RegExp(signed ? r'^-?\d*$' : r'^\d*$'))
            ],
            initialValue: initialValue == null || initialValue == 0
                ? ''
                : initialValue.toString(),
            validator: validator != null
                ? (value) => validator(value!.isNotEmpty ? int.parse(value) : 0)
                : null,
            onSaved: onSaved != null
                ? (value) => onSaved(
                    value != null && value.isNotEmpty ? int.parse(value) : 0)
                : null,
            onFieldSubmitted: onFieldSubmitted != null
                ? (value) =>
                    onFieldSubmitted(value.isNotEmpty ? int.parse(value) : 0)
                : null);
}

class DecimalInput extends StringInput {
  DecimalInput(
      {super.key,
      super.fieldKey,
      required super.l10nKey,
      super.l10nKeySummary,
      super.iconData,
      double? initialValue,
      super.autofocus,
      FormFieldValidator<double>? validator,
      FormFieldSetter<double>? onSaved})
      : super(
            keyboardType: const TextInputType.numberWithOptions(
                decimal: true, signed: true),
            initialValue: initialValue == null || initialValue == 0.0
                ? ''
                : initialValue.toString(),
            validator: validator != null
                ? (value) =>
                    validator(value!.isNotEmpty ? double.parse(value) : 0)
                : null,
            onSaved: onSaved != null
                ? (value) =>
                    onSaved(value!.isNotEmpty ? double.parse(value) : 0.0)
                : null);
}
