// Common components for input widgets
import 'package:flutter/material.dart';

typedef OptionBuilder = List<PopupMenuEntry<String>> Function(BuildContext);

class DefaultInputDecoration extends InputDecoration {
  DefaultInputDecoration(
      {super.labelText,
      super.helperText,
      super.helperMaxLines,
      IconData? iconData,
      Widget? optionButton,
      Widget? actionButton})
      : super(
            prefixIcon: iconData != null ? Icon(iconData) : null,
            suffixIcon: optionButton ?? actionButton);
}
