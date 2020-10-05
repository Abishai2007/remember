// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'localizations/messages_all.dart';

class ArchSampleLocalizations {
  ArchSampleLocalizations(this.locale);

  final Locale locale;

  static Future<ArchSampleLocalizations> load(Locale locale) {
    return initializeMessages(locale.toString()).then((_) {
      return ArchSampleLocalizations(locale);
    });
  }

  static ArchSampleLocalizations of(BuildContext context) {
    return Localizations.of<ArchSampleLocalizations>(
        context, ArchSampleLocalizations);
  }

  String get verses => Intl.message(
        'Verses',
        name: 'verses',
        args: [],
        locale: locale.toString(),
      );

  String get scores => Intl.message(
        'Scores',
        name: 'scores',
        args: [],
        locale: locale.toString(),
      );

  String get showAll => Intl.message(
        'Show All',
        name: 'showAll',
        args: [],
        locale: locale.toString(),
      );

  String get showActive => Intl.message(
        'Show Active',
        name: 'showActive',
        args: [],
        locale: locale.toString(),
      );

  String get showDue => Intl.message(
        'Show Due',
        name: 'showDue',
        args: [],
        locale: locale.toString(),
      );

  String get newVerseHint => Intl.message(
        'What needs to be done?',
        name: 'newVerseHint',
        args: [],
        locale: locale.toString(),
      );

  String get markAllDue => Intl.message(
        'Mark all due',
        name: 'markAllDue',
        args: [],
        locale: locale.toString(),
      );

  String get markAllUndue => Intl.message(
        'Mark all undue',
        name: 'markAllUndue',
        args: [],
        locale: locale.toString(),
      );

  String get clearDue => Intl.message(
        'Clear due',
        name: 'clearDue',
        args: [],
        locale: locale.toString(),
      );

  String get addVerse => Intl.message(
        'Add Verse',
        name: 'addVerse',
        args: [],
        locale: locale.toString(),
      );

  String get editVerse => Intl.message(
        'Edit Verse',
        name: 'editVerse',
        args: [],
        locale: locale.toString(),
      );

  String get saveChanges => Intl.message(
        'Save changes',
        name: 'saveChanges',
        args: [],
        locale: locale.toString(),
      );

  String get filterVerses => Intl.message(
        'Filter Verses',
        name: 'filterVerses',
        args: [],
        locale: locale.toString(),
      );

  String get deleteVerse => Intl.message(
        'Delete Verse',
        name: 'deleteVerse',
        args: [],
        locale: locale.toString(),
      );

  String get verseDetails => Intl.message(
        'Verse Details',
        name: 'verseDetails',
        args: [],
        locale: locale.toString(),
      );

  String get emptyVerseError => Intl.message(
        'Please enter some text',
        name: 'emptyVerseError',
        args: [],
        locale: locale.toString(),
      );

  String get passagesHint => Intl.message(
        'Additional Passages...',
        name: 'passagesHint',
        args: [],
        locale: locale.toString(),
      );

  String get dueVerses => Intl.message(
        'Due Verses',
        name: 'dueVerses',
        args: [],
        locale: locale.toString(),
      );

  String get activeVerses => Intl.message(
        'Active Verses',
        name: 'activeVerses',
        args: [],
        locale: locale.toString(),
      );

  String verseDeleted(String reference) => Intl.message(
        'Deleted "$reference"',
        name: 'verseDeleted',
        args: [reference],
        locale: locale.toString(),
      );

  String get undo => Intl.message(
        'Undo',
        name: 'undo',
        args: [],
        locale: locale.toString(),
      );

  String get deleteVerseConfirmation => Intl.message(
        'Delete this verse?',
        name: 'deleteVerseConfirmation',
        args: [],
        locale: locale.toString(),
      );

  String get delete => Intl.message(
        'Delete',
        name: 'delete',
        args: [],
        locale: locale.toString(),
      );

  String get cancel => Intl.message(
        'Cancel',
        name: 'cancel',
        args: [],
        locale: locale.toString(),
      );
}

class ArchSampleLocalizationsDelegate
    extends LocalizationsDelegate<ArchSampleLocalizations> {
  @override
  Future<ArchSampleLocalizations> load(Locale locale) =>
      ArchSampleLocalizations.load(locale);

  @override
  bool shouldReload(ArchSampleLocalizationsDelegate old) => false;

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode.toLowerCase().contains('en');
}
