// Toggle input widgets
import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import 'input_common.dart';

class FontToggle extends StatefulWidget {
  final String l10nKey;
  final String? l10nKeySummary;
  final IconData? iconData;
  final FontType? initialValue;
  final bool? autofocus;
  final Widget? actionButton;
  final ValueChanged<FontType>? onChanged;
  final FormFieldSetter<FontType>? onSaved;
  final void Function(FontType)? onFieldSubmitted;

  const FontToggle(
      {super.key,
      required this.l10nKey,
      this.l10nKeySummary,
      this.iconData,
      this.initialValue,
      this.autofocus,
      this.actionButton,
      this.onChanged,
      this.onSaved,
      this.onFieldSubmitted});

  @override
  State<FontToggle> createState() => _FontToggleState();
}

class _FontToggleState extends State<FontToggle> {
  static const double RADIO_SIZE = 24;
  FontType? _fontType;

  @override
  void initState() {
    _fontType = widget.initialValue;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: DefaultInputDecoration(
        iconData: widget.iconData,
        labelText: L10n.of(context).t8(widget.l10nKey),
        helperText: widget.l10nKeySummary != null
            ? L10n.of(context).t8(widget.l10nKeySummary!)
            : '',
      ),
      child: Row(children: <Widget>[
        Expanded(
            child: Row(children: [
          ConstrainedBox(
              constraints: const BoxConstraints(
                  maxHeight: RADIO_SIZE, maxWidth: RADIO_SIZE),
              child: Radio<FontType>(
                value: FontType.Sans,
                groupValue: _fontType,
                onChanged: _onChanged,
              )),
          SizedBox(width: 4.0),
          Text(
            'Sans',
            style: TextStyle(fontFamily: FontType.Sans.name),
          ),
        ])),
        Expanded(
            child: Row(children: [
          ConstrainedBox(
            constraints: const BoxConstraints(
                maxHeight: RADIO_SIZE, maxWidth: RADIO_SIZE),
            child: Radio<FontType?>(
              value: FontType.Serif,
              groupValue: _fontType,
              onChanged: _onChanged,
            ),
          ),
          SizedBox(width: 4.0),
          Text(
            'Serif',
            style: TextStyle(fontFamily: FontType.Serif.name),
          )
        ])),
        Expanded(
            child: Row(children: [
          ConstrainedBox(
            constraints: const BoxConstraints(
                maxHeight: RADIO_SIZE, maxWidth: RADIO_SIZE),
            child: Radio<FontType?>(
              value: FontType.Mono,
              groupValue: _fontType,
              onChanged: _onChanged,
            ),
          ),
          SizedBox(width: 4.0),
          Text(
            'Mono',
            style: TextStyle(fontFamily: FontType.Mono.name),
          )
        ])),
      ]),
    );
  }

  void _onChanged(FontType? value) {
    if (widget.onChanged != null && value != null) widget.onChanged!(value);
    setState(() {
      _fontType = value;
      if (widget.onSaved != null) widget.onSaved!(value);
    });
  }
}

class BoolToggle extends StatefulWidget {
  final String l10nKey;
  final String? l10nKeySummary;
  final IconData? iconData;
  final bool? initialValue;
  final bool? autofocus;
  final ValueChanged<bool>? onChanged;
  final FormFieldSetter<bool>? onSaved;

  const BoolToggle(
      {super.key,
      required this.l10nKey,
      this.l10nKeySummary,
      this.iconData,
      this.initialValue,
      this.autofocus,
      this.onChanged,
      this.onSaved});

  @override
  State<BoolToggle> createState() => _BoolToggleState();
}

class _BoolToggleState extends State<BoolToggle> {
  static const double SWITCH_HEIGHT = 24;
  late bool? _boolValue;

  @override
  void initState() {
    _boolValue = widget.initialValue;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: DefaultInputDecoration(
        iconData: widget.iconData,
        labelText: L10n.of(context).t8(widget.l10nKey),
        helperText: widget.l10nKeySummary != null
            ? L10n.of(context).t8(widget.l10nKeySummary!)
            : '',
      ),
      child: Row(children: <Widget>[
        Expanded(
            child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: SWITCH_HEIGHT),
              child: Switch(
                value: _boolValue ?? false,
                onChanged: _onChanged,
              ))
        ])),
      ]),
    );
  }

  void _onChanged(bool value) {
    if (widget.onChanged != null) widget.onChanged!(value);
    setState(() {
      _boolValue = value;
      if (widget.onSaved != null) widget.onSaved!(value);
    });
  }
}
