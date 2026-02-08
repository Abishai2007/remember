import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import 'typograph_controller.dart';
import 'typograph_formatter.dart';

/// Input field that lets users preview and format text.
/// Formatting rules are applied as in Typogram, using a TextEditingController.
/// Special characters are displayed but dimmed.
class Typograph extends StatefulWidget {
  final GlobalKey<FormFieldState>? fieldKey;
  final String l10nKey;
  final String? l10nKeySummary;
  final TextDirection? textDirection;
  final String? initialValue;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final FormFieldSetter<String>? onSaved;
  final FocusNode? focusNode;
  final int? maxLines;
  final int? minLines;
  final AutovalidateMode? autovalidateMode;
  final bool? autofocus;
  final void Function(String)? onFieldSubmitted;
  final String? fontFamily;
  final List<String>? fontFamilyFallback;
  final bool linksIncluded;

  const Typograph({
    super.key,
    this.fieldKey,
    required this.l10nKey,
    this.l10nKeySummary,
    this.textDirection,
    this.initialValue,
    this.controller,
    this.validator,
    this.onChanged,
    this.onSaved,
    this.focusNode,
    this.maxLines = 3,
    this.minLines = 1,
    this.autovalidateMode,
    this.autofocus,
    this.onFieldSubmitted,
    this.fontFamily,
    this.fontFamilyFallback,
    this.linksIncluded = false,
  });

  @override
  State<Typograph> createState() => _TypographState();
}

class _TypographState extends State<Typograph> {
  late TypographController _controller;
  late TypographFormatter _formatter;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller as TypographController? ??
        TypographController(
          text: widget.initialValue ?? '',
          fontFamily: widget.fontFamily,
          fontFamilyFallback: widget.fontFamilyFallback,
          linksIncluded: widget.linksIncluded,
        );
    _formatter = TypographFormatter(_controller);
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StringInput(
      fieldKey: widget.fieldKey,
      l10nKey: widget.l10nKey,
      l10nKeySummary: widget.l10nKeySummary,
      textDirection: widget.textDirection,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      autofocus: widget.autofocus,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      controller: _controller,
      focusNode: widget.focusNode,
      onChanged: (value) {
        if (widget.onChanged != null) {
          widget.onChanged!(value);
        }
      },
      onSaved: widget.onSaved,
      onFieldSubmitted: widget.onFieldSubmitted,
      inputFormatters: [_formatter],
      contextMenuBuilder: (context, editableTextState) {
        return _controller.buildContextMenu(context, editableTextState);
      },
    );
  }
}


