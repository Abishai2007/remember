// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = MessageLookup();

// ignore: unused_element
final _keepAnalysisHappy = Intl.defaultLocale;

// ignore: non_constant_identifier_names
typedef MessageIfAbsent = void Function(String message_str, List args);

class MessageLookup extends MessageLookupByLibrary {
  @override
  String get localeName => 'en';

  static String m0(reference) => 'Deleted "${reference}"';

  @override
  final messages = _notInlinedMessages(_notInlinedMessages);

  static Map<String, dynamic> _notInlinedMessages(_) => {
        'activeVerses': MessageLookupByLibrary.simpleMessage('Active Verses'),
        'addVerse': MessageLookupByLibrary.simpleMessage('Add Verse'),
        'cancel': MessageLookupByLibrary.simpleMessage('Cancel'),
        'clearDue':
            MessageLookupByLibrary.simpleMessage('Clear due'),
        'dueVerses':
            MessageLookupByLibrary.simpleMessage('Due Verses'),
        'delete': MessageLookupByLibrary.simpleMessage('Delete'),
        'deleteVerse': MessageLookupByLibrary.simpleMessage('Delete Verse'),
        'deleteVerseConfirmation':
            MessageLookupByLibrary.simpleMessage('Delete this verse?'),
        'editVerse': MessageLookupByLibrary.simpleMessage('Edit Verse'),
        'emptyVerseError':
            MessageLookupByLibrary.simpleMessage('Please enter some text'),
        'filterVerses': MessageLookupByLibrary.simpleMessage('Filter Verses'),
        'markAllDue':
            MessageLookupByLibrary.simpleMessage('Mark all due'),
        'markAllUndue':
            MessageLookupByLibrary.simpleMessage('Mark all undue'),
        'newVerseHint':
            MessageLookupByLibrary.simpleMessage('What needs to be done?'),
        'passagesHint':
            MessageLookupByLibrary.simpleMessage('Additional Passages...'),
        'saveChanges': MessageLookupByLibrary.simpleMessage('Save changes'),
        'showActive': MessageLookupByLibrary.simpleMessage('Show Active'),
        'showAll': MessageLookupByLibrary.simpleMessage('Show All'),
        'showDue': MessageLookupByLibrary.simpleMessage('Show Due'),
        'scores': MessageLookupByLibrary.simpleMessage('Scores'),
        'verseDeleted': m0,
        'verseDetails': MessageLookupByLibrary.simpleMessage('Verse Details'),
        'verses': MessageLookupByLibrary.simpleMessage('Verses'),
        'undo': MessageLookupByLibrary.simpleMessage('Undo')
      };
}
