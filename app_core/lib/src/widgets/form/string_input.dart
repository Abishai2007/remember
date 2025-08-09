// String input widget

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class StringInput extends StatefulWidget {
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
  final ScrollController? scrollController;
  final bool enableHorizontalScrolling;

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
      this.contextMenuBuilder,
      this.scrollController,
      this.enableHorizontalScrolling = true});

  @override
  State<StringInput> createState() => _StringInputState();
}

class _StringInputState extends State<StringInput> {
  late final FocusNode _focusNode;
  ScrollController? _scrollController;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);
    
    // Initialize scroll controller for horizontal scrolling on iOS
    if (widget.enableHorizontalScrolling/* && widget.maxLines == 1*/) {
      _scrollController = widget.scrollController ?? ScrollController();
    }
  }

  @override
  Widget build(BuildContext context) {
    // On web, disable the browser's context menu to ensure we show Flutter's menu
    if (kIsWeb) {
      BrowserContextMenu.disableContextMenu();
    }

    Widget textField = TextFormField(
      key: widget.fieldKey,
      decoration: DefaultInputDecoration(
        iconData: widget.iconData,
        labelText: L10n.of(context).t8(widget.l10nKey),
        helperText: widget.l10nKeySummary != null
            ? L10n.of(context).t8(widget.l10nKeySummary!)
            : '',
        optionButton: widget.optionBuilder != null
            ? _optionButton(widget.optionBuilder!,
                tooltip: widget.optionTooltip)
            : null,
        actionButton: widget.actionButton,
      ),
      textDirection: widget.textDirection,
      autofillHints: widget.autofillHints,
      initialValue:
          widget.controller == null ? widget.initialValue ?? '' : null,
      autofocus: widget.autofocus ?? false,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      obscureText: widget.obscureText,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      controller: widget.controller,
      focusNode: _focusNode,
      onChanged: widget.onChanged,
      onSaved: ((value) => widget.onSaved != null
          ? widget.onSaved!(value!.isNotEmpty ? value : null)
          : null),
      onFieldSubmitted: widget.onFieldSubmitted,
      // If no context menu builder is provided, use the default one which shows Flutter's standard menu items
      contextMenuBuilder:
          widget.contextMenuBuilder ?? _defaultContextMenuBuilder,
      scrollController: _scrollController,
    );
    
    // Wrap with GestureDetector for iOS horizontal scrolling
    if (/*widget.enableHorizontalScrolling &&
        widget.maxLines == 1 && */
        _scrollController != null /*&&
        !kIsWeb &&
        Platform.isIOS*/) {
      return GestureDetector(
        onPanUpdate: (details) {
          // Handle horizontal pan gestures for scrolling text content
          if (_scrollController!.hasClients) {
            final double delta = details.delta.dx;
            final double currentOffset = _scrollController!.offset;
            final double newOffset = (currentOffset - delta * 2.0)
                .clamp(0.0, _scrollController!.position.maxScrollExtent);
            
            _scrollController!.jumpTo(newOffset);
          }
        },
        child: textField,
      );
    }
    
    return textField;
  }

  PopupMenuButton<String> _optionButton(OptionBuilder builder,
      {String? tooltip}) {
    return PopupMenuButton<String>(
      tooltip: tooltip,
      icon: const Icon(Icons.arrow_drop_down),
      onSelected: (String result) {
        widget.fieldKey!.currentState!.didChange(result);
      },
      itemBuilder: builder,
    );
  }

  // Default context menu builder that uses Flutter's standard menu items
  Widget _defaultContextMenuBuilder(
      BuildContext context, EditableTextState editableTextState) {
    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: editableTextState.contextMenuAnchors,
      buttonItems: editableTextState.contextMenuButtonItems,
    );
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus) {
      I<TextFocus>().addFocusKey(widget.l10nKey);
    } else {
      I<TextFocus>().removeFocusKey(widget.l10nKey);
    }
  }

  @override
  dispose() {
    I<TextFocus>().removeFocusKey(widget.l10nKey);
    _focusNode.removeListener(_onFocusChange);
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    if (_scrollController != null && widget.scrollController == null) {
      _scrollController!.dispose();
    }
    super.dispose();
  }
}
