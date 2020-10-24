import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MissingTranslationException implements Exception {
  String key;
  MissingTranslationException(this.key);
  String toString() => 'No translation found for $key.';
}

class L10ns {
  final Locale locale;

  L10ns(this.locale);

  // Helper method to keep the code in the widgets concise
  // Localizations are accessed using an InheritedWidget "of" syntax
  static L10ns of(BuildContext context) {
    return Localizations.of<L10ns>(context, L10ns);
  }

  // Static member to have a simple access to the delegate from the MaterialApp
  static const LocalizationsDelegate<L10ns> delegate = _L10nsDelegate();

  Map<String, String> _localizedStrings;

  Future<bool> load() async {
    // Load the language JSON file from the "l10n" folder
    String jsonString =
    await rootBundle.loadString('assets/l10n/${locale.languageCode}.json');
    Map<String, dynamic> jsonMap = json.decode(jsonString);

    _localizedStrings = jsonMap.map((key, value) {
      return MapEntry(key, value.toString());
    });

    return true;
  }

  // This method will be called from every widget which needs a localized text
  String t8(String key, [List<String> params]) {
    if(_localizedStrings[key] == null) throw MissingTranslationException(key);
    return params != null ? interpolate(_localizedStrings[key], params) : _localizedStrings[key];
  }

  /// Replaces numbered placeholders (#0, #1, ...) with Strings
  static String interpolate(String text, List<String> params) {
    var positions = RegExp(r'#(\d+)');
    for (var match in positions.allMatches(text)) {
      var pos = int.parse(match.group(1));
      text = text.replaceAll('#$pos', params[pos]);
    }
    return text;
  }
}

// LocalizationsDelegate is a factory for a set of localized resources
// In this case, the localized strings will be gotten in an L10ns object
class _L10nsDelegate extends LocalizationsDelegate<L10ns> {
  // This delegate instance will never change (it doesn't even have fields!)
  // It can provide a constant constructor.
  const _L10nsDelegate();

  @override
  bool isSupported(Locale locale) {
    // Include all of your supported language codes here
    return ['en', 'de'].contains(locale.languageCode);
  }

  @override
  Future<L10ns> load(Locale locale) async {
    // L10ns class is where the JSON loading actually runs
    L10ns localizations = new L10ns(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_L10nsDelegate old) => false;
}
