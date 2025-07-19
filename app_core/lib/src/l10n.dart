import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_core.dart';

/// Exception thrown when a translation key is not found.
class MissingTranslationException implements Exception {
  /// The missing translation key.
  final String key;

  /// Creates a [MissingTranslationException] with the given [key].
  MissingTranslationException(this.key);

  @override
  String toString() => 'No translation found for key: $key.';
}

/// A utility class for localization.
class L10n {
  /// A future that completes when the L10n instance is initialized.
  static Future<void> get initialized => _completer.future;
  static final Completer<void> _completer = Completer<void>();

  static L10n? _current;

  /// The current locale.
  final Locale locale;

  /// Creates an [L10n] instance with the given [locale].
  ///
  /// If [TextUtil.appLocale(locale)] returns null, defaults to English (en).
  L10n(Locale locale)
      : locale = TextUtil.appLocale(locale) ?? const Locale('en');

  /// Retrieves the L10n instance from the widget tree.
  ///
  /// If registered in [I], it returns the registered instance.
  /// Otherwise, it uses [Localizations.of] to find the nearest L10n instance.
  static L10n of(BuildContext context) {
    if (I.isRegistered<L10n>()) return I<L10n>(); // For mocking in unit tests
    return Localizations.of<L10n>(context, L10n)!;
  }

  /// The delegate for this localization.
  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// Retrieves the current L10n instance without requiring a [BuildContext].
  ///
  /// Throws an error if the [L10n] is not initialized.
  static L10n get current {
    if (I.isRegistered<L10n>()) return I<L10n>(); // For mocking in unit tests
    if (_current == null) {
      throw StateError('L10n.current accessed before initialization.');
    }
    return _current!;
  }

  late final Map<String, String> _localizedStrings;

  /// Loads the localized strings from the asset bundle.
  Future<void> load() async {
    final String jsonString =
        await rootBundle.loadString('assets/l10n/${_localeCode()}.json');
    final Map<String, dynamic> jsonMap = json.decode(jsonString);

    _localizedStrings = jsonMap.map((key, value) {
      return MapEntry(key, value.toString());
    });
  }

  /// Returns the locale code for the current locale, normalized for specific
  /// language codes.
  ///
  /// Replaces 'no' or 'nn' with 'nb'.
  String _localeCode() {
    final languageCode =
        ['no', 'nn'].contains(locale.languageCode) ? 'nb' : locale.languageCode;
    if (locale.scriptCode != null) {
      return '${languageCode}_${locale.scriptCode}';
    }
    return languageCode;
  }

  /// Translates the given [key] using the loaded localized strings.
  ///
  /// If [params] are provided, they are used to replace placeholders in the
  /// translated string.
  String t8(String key, [List<String>? params]) {
    if (_localizedStrings[key] == null) return key;
    return params != null
        ? _interpolate(_localizedStrings[key]!, params)
        : _localizedStrings[key]!;
  }

  /// Replaces numbered placeholders (#1, #2, ...) with the given [params].
  String _interpolate(String text, List<String> params) {
    String result = text;
    for (int i = 0; i < params.length; i++) {
      final placeholder = RegExp('#${i + 1}');
      result = result.replaceFirst(placeholder, params[i]);
    }
    return result;
  }

  /// Joins two sentences with locale-appropriate punctuation.
  String joinSentences(String first, String second) {
    final lang = locale.languageCode;
    if (lang == 'zh' || lang == 'ja') {
      return '$first。$second';
    }
    return '$first. $second';
  }
}

/// A localization delegate for [L10n].
class _L10nDelegate extends LocalizationsDelegate<L10n> {
  /// Creates a const [_L10nDelegate].
  const _L10nDelegate();

  @override
  bool isSupported(Locale locale) {
    return TextUtil.appLocales
        .any((available) => available.languageCode == locale.languageCode);
  }

  @override
  Future<L10n> load(Locale locale) async {
    final L10n localizations = L10n(locale);
    await localizations.load();
    L10n._current = localizations;
    if (!L10n._completer.isCompleted) L10n._completer.complete();
    return localizations;
  }

  @override
  bool shouldReload(_L10nDelegate old) => false;
}
