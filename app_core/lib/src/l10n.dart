import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:time_machine/time_machine.dart';

import '../app_core.dart';

class MissingTranslationException implements Exception {
  String key;

  MissingTranslationException(this.key);

  @override
  String toString() => 'No translation found for $key.';
}

class L10n {
  static final Completer<void> _completer = Completer();
  static Future<void> initialized = _completer.future;
  static L10n? _current;
  late Locale locale;
  late Culture culture;

  L10n(Locale locale)
      : locale = TextUtil.appLocale(locale) ?? const Locale('en');

  // Helper method to keep the code in the widgets concise
  // Localizations are accessed using an InheritedWidget "of" syntax
  static L10n of(BuildContext context) {
    if(I.isRegistered<L10n>()) return I<L10n>();  // for mocking in unit tests
    return Localizations.of<L10n>(context, L10n)!;
  }

  // Static member to have a simple access to the delegate from the MaterialApp
  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  // Convenience access to the current L10n without context
  static L10n get current {
    if(I.isRegistered<L10n>()) return I<L10n>();  // for mocking in unit tests
    return _current!;
  }

  late Map<String, String> _localizedStrings;

  Future<bool> load() async {
    // Load the language JSON file from the "l10n" folder
    String jsonString =
        await rootBundle.loadString('assets/l10n/${localeCode('_')}.json');
    Map<String, dynamic> jsonMap = json.decode(jsonString);

    _localizedStrings = jsonMap.map((key, value) {
      return MapEntry(key, value.toString());
    });
    final timeZone = await FlutterTimezone.getLocalTimezone();
    print('Current time zone: $timeZone');
    await TimeMachine.initialize({
      'rootBundle': rootBundle,
      'culture': localeCode('-'),
      'timeZone': TimezoneLinker.link(timeZone),
    });
    culture = (await Cultures.getCulture(localeCode('-')))!;
    return true;
  }

  String localeCode(String delimiter) {
    var result =
        ['no', 'nn'].contains(locale.languageCode) ? 'nb' : locale.languageCode;
    if (locale.scriptCode != null) result += '$delimiter${locale.scriptCode}';
    return result;
  }

  // This method will be called from every widget which needs a localized text
  String t8(String key, [List<String>? params]) {
    if (_localizedStrings[key] == null) return key;
    return params != null
        ? interpolate(_localizedStrings[key], params)!
        : _localizedStrings[key]!;
  }

  /// Replaces numbered placeholders (#1, #2, ...) with Strings
  static String? interpolate(String? text, List<String> params) {
    for (int i = 0; i < params.length; i++) {
      final placeholder = RegExp('#${i + 1}');
      text = text!.replaceFirst(placeholder, params[i]);
    }
    return text;
  }
}

// LocalizationsDelegate is a factory for a set of localized resources
// In this case, the localized strings will be gotten in an L10n object
class _L10nDelegate extends LocalizationsDelegate<L10n> {
  // This delegate instance will never change (it doesn't even have fields!)
  // It can provide a constant constructor.
  const _L10nDelegate();

  @override
  bool isSupported(Locale locale) {
    // Include all of your supported language codes here
    return TextUtil.appLocales
        .any((available) => available.languageCode == locale.languageCode);
  }

  @override
  Future<L10n> load(Locale locale) async {
    // L10ns class is where the JSON loading actually runs
    L10n localizations = L10n(locale);
    await localizations.load();
    L10n._current = localizations;
    L10n._completer.complete();
    return localizations;
  }

  @override
  bool shouldReload(_L10nDelegate old) => false;
}
