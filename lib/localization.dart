import 'package:flutter/material.dart';

class RememMeLocalizations {
  static RememMeLocalizations of(BuildContext context) {
    return Localizations.of<RememMeLocalizations>(
      context,
      RememMeLocalizations,
    );
  }

  String get appTitle => "Remember Me";
  String get addVerse => "Add Verse";
  String get filterVerses => "Filter Verses";
  String get showAll => "Show All";
  String get showActive => "Show Active";
  String get showSelected => "Show Selected";
  String get markAllUnselected => "Mark All Unselected";
  String get markAllSelected => "Mark All Selected";
  String get clearSelected => "Clear Selected";
  String get stats => "Stats";
  String get verses => "Verses";
}

class FlutterBlocLocalizationsDelegate
    extends LocalizationsDelegate<RememMeLocalizations> {
  @override
  Future<RememMeLocalizations> load(Locale locale) =>
      Future(() => RememMeLocalizations());

  @override
  bool shouldReload(FlutterBlocLocalizationsDelegate old) => false;

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode.toLowerCase().contains("en");
}