// Autocomplete input widgets
import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'string_input.dart';

class StringAutocomplete extends StatelessWidget {
  final FutureOr<Iterable<String>> Function(TextEditingValue) optionsBuilder;
  final String? initialValue;
  final GlobalKey<FormFieldState>? fieldKey;
  final String l10nKey;
  final String? l10nKeySummary;
  final TextDirection textDirection;
  final bool? autofocus;
  final AutovalidateMode? autovalidateMode;
  final String? Function(String?)? validator;
  final FormFieldSetter<String>? onSaved;

  const StringAutocomplete(
      {super.key,
      required this.optionsBuilder,
      this.initialValue,
      this.fieldKey,
      required this.l10nKey,
      this.l10nKeySummary,
      this.textDirection = TextDirection.ltr,
      this.autofocus,
      this.autovalidateMode,
      this.validator,
      this.onSaved});

  @override
  Widget build(BuildContext context) {
    return CustomAutocomplete<String>(
      optionsBuilder: optionsBuilder,
      initialValue: TextEditingValue(text: initialValue ?? ''),
      fieldViewBuilder: (BuildContext context,
          TextEditingController textEditingController,
          FocusNode focusNode,
          VoidCallback onFieldSubmitted) {
        return StringInput(
            fieldKey: fieldKey,
            l10nKey: l10nKey,
            l10nKeySummary: l10nKeySummary,
            textDirection: textDirection,
            autofocus: autofocus,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: validator,
            controller: textEditingController,
            focusNode: focusNode,
            onFieldSubmitted: (_) => onFieldSubmitted(),
            onSaved: onSaved);
      },
    );
  }
}

class CustomAutocomplete<T extends Object> extends Autocomplete<T> {
  const CustomAutocomplete({
    super.key,
    required super.optionsBuilder,
    required super.fieldViewBuilder,
    super.initialValue,
  });

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<T>(
      displayStringForOption: displayStringForOption,
      fieldViewBuilder: fieldViewBuilder,
      initialValue: initialValue,
      optionsBuilder: optionsBuilder,
      optionsViewBuilder: optionsViewBuilder ??
          (BuildContext context, AutocompleteOnSelected<T> onSelected,
              Iterable<T> options) {
            return _AutocompleteOptions<T>(
              displayStringForOption: displayStringForOption,
              onSelected: onSelected,
              options: options,
              maxOptionsHeight: optionsMaxHeight,
            );
          },
      onSelected: onSelected,
    );
  }
}

class _AutocompleteOptions<T extends Object> extends StatelessWidget {
  const _AutocompleteOptions({
    super.key,
    required this.displayStringForOption,
    required this.onSelected,
    required this.options,
    required this.maxOptionsHeight,
  });

  final AutocompleteOptionToString<T> displayStringForOption;
  final AutocompleteOnSelected<T> onSelected;
  final Iterable<T> options;
  final double maxOptionsHeight;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: Material(
        elevation: 4.0,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxOptionsHeight),
          child: ListView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            itemCount: options.length,
            itemBuilder: (BuildContext context, int index) {
              final T option = options.elementAt(index);
              return InkWell(
                onTap: () {
                  onSelected(option);
                },
                child: Builder(builder: (BuildContext context) {
                  final bool highlight =
                      AutocompleteHighlightedOption.of(context) == index;
                  if (highlight) {
                    SchedulerBinding.instance
                        .addPostFrameCallback((Duration timeStamp) {
                      Scrollable.ensureVisible(context, alignment: 0.5);
                    });
                  }
                  return Container(
                    color: highlight ? Theme.of(context).focusColor : null,
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      displayStringForOption(option),
                      style: TextStyle(fontFamily: FontType.Sans.name),
                    ),
                  );
                }),
              );
            },
          ),
        ),
      ),
    );
  }
}
