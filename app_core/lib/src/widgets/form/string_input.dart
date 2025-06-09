// String input widget

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;


class StringInput extends StatelessWidget {
  final GlobalKey<FormFieldState>? fieldKey;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLines;
  final int? minLines;
  final bool obscureText;
  final String l10nKey;
  final String? l10nKeySummary;
  final TextDirection? textDirection;
  final IconData? iconData;
  final List<String>? autofillHints;
  final String? initialValue;
  final bool? autofocus;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode? autovalidateMode;
  final OptionBuilder? optionBuilder;
  final String? optionTooltip;
  final Widget? actionButton;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final FormFieldSetter<String>? onSaved;
  final void Function(String)? onFieldSubmitted;
  final Widget Function(BuildContext, EditableTextState)? contextMenuBuilder;

  const StringInput(
      {super.key,
      this.fieldKey,
      this.keyboardType,
      this.inputFormatters,
      this.maxLines = 1,
      this.minLines,
      this.obscureText = false,
      required this.l10nKey,
      this.l10nKeySummary,
      this.textDirection = TextDirection.ltr,
      this.iconData,
      this.autofillHints,
      this.initialValue,
      this.autofocus,
      this.validator,
      this.autovalidateMode,
      this.optionBuilder,
      this.optionTooltip,
      this.actionButton,
      this.controller,
      this.focusNode,
      this.onChanged,
      this.onSaved,
      this.onFieldSubmitted,
      this.contextMenuBuilder});

  @override
  Widget build(BuildContext context) {
    // On web, disable the browser's context menu to ensure we show Flutter's menu
    if (kIsWeb) {
      BrowserContextMenu.disableContextMenu();
    }

    return TextFormField(
      key: fieldKey,
      decoration: DefaultInputDecoration(
        iconData: iconData,
        labelText: L10n.of(context).t8(l10nKey),
        helperText:
            l10nKeySummary != null ? L10n.of(context).t8(l10nKeySummary!) : '',
        optionButton: optionBuilder != null
            ? _optionButton(optionBuilder!, tooltip: optionTooltip)
            : null,
        actionButton: actionButton,
      ),
      textDirection: textDirection,
      autofillHints: autofillHints,
      initialValue: controller == null ? initialValue ?? '' : null,
      autofocus: autofocus ?? false,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      minLines: minLines,
      obscureText: obscureText,
      validator: validator,
      autovalidateMode: autovalidateMode,
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onSaved: ((value) =>
          onSaved != null ? onSaved!(value!.isNotEmpty ? value : null) : null),
      onFieldSubmitted: onFieldSubmitted,
      // If no context menu builder is provided, use the default one which shows Flutter's standard menu items
      contextMenuBuilder: contextMenuBuilder ?? _defaultContextMenuBuilder,
    );
  }

  PopupMenuButton<String> _optionButton(OptionBuilder builder, {String? tooltip}) {
    return PopupMenuButton<String>(
      tooltip: tooltip,
      icon: const Icon(Icons.arrow_drop_down),
      onSelected: (String result) {
        fieldKey!.currentState!.didChange(result);
      },
      itemBuilder: builder,
    );
  }

  // Default context menu builder that uses Flutter's standard menu items
  Widget _defaultContextMenuBuilder(BuildContext context, EditableTextState editableTextState) {
    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: editableTextState.contextMenuAnchors,
      buttonItems: editableTextState.contextMenuButtonItems,
    );
  }
}
