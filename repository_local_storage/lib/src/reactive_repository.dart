// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'dart:async';
import 'dart:core';

import 'package:meta/meta.dart';
import 'package:rxdart/subjects.dart';
import 'package:verses_repository_core/verses_repository_core.dart';

/// A class that glues together our local file storage and web client. It has a
/// clear responsibility: Load Verses and Persist verses.
class ReactiveLocalStorageRepository implements ReactiveVersesRepository {
  final VersesRepository _repository;
  final BehaviorSubject<List<Verse>> _subject;
  bool _loaded = false;

  ReactiveLocalStorageRepository({
    @required VersesRepository repository,
    List<Verse> seedValue,
  })  : _repository = repository,
        _subject = seedValue != null
            ? BehaviorSubject<List<Verse>>.seeded(seedValue)
            : BehaviorSubject<List<Verse>>();

  @override
  Future<void> addNewVerse(Verse verse) async {
    _subject.add([..._subject.value, verse]);

    await _repository.saveVerses(_subject.value);
  }

  @override
  Future<void> deleteVerse(List<int> idList) async {
    _subject.add(
      List<Verse>.unmodifiable(_subject.value.fold<List<Verse>>(
        <Verse>[],
        (prev, entity) {
          return idList.contains(entity.id) ? prev : (prev..add(entity));
        },
      )),
    );

    await _repository.saveVerses(_subject.value);
  }

  @override
  Stream<List<Verse>> verses() {
    if (!_loaded) _loadVerses();

    return _subject.stream;
  }

  void _loadVerses() {
    _loaded = true;

    _repository.loadVerses().then((entities) {
      _subject.add(List<Verse>.unmodifiable(
        [if (_subject.value != null) ..._subject.value, ...entities],
      ));
    });
  }

  @override
  Future<void> updateVerse(Verse update) async {
    _subject.add(
      List<Verse>.unmodifiable(_subject.value.fold<List<Verse>>(
        <Verse>[],
        (prev, entity) => prev..add(entity.id == update.id ? update : entity),
      )),
    );

    await _repository.saveVerses(_subject.value);
  }
}
