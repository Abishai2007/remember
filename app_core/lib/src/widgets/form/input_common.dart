// Common components for input widgets
import 'package:flutter/material.dart';
import 'package:app_core/app_core.dart';

typedef OptionBuilder = List<PopupMenuEntry<String>> Function(BuildContext);

class DefaultInputDecoration extends InputDecoration {
  DefaultInputDecoration(
      {super.labelText,
      super.helperText,
      IconData? iconData,
      Widget? optionButton,
      Widget? actionButton})
      : super(
            prefixIcon: iconData != null ? Icon(iconData) : null,
            suffixIcon: optionButton ?? actionButton);
}
