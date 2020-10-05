// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'dart:async';
import 'dart:core';

import 'verse_entity.dart';

/// A data layer class works with reactive data sources, such as Firebase. This
/// class emits a Stream of VerseEntities. The data layer of the app.
///
/// How and where it stores the entities should defined in a concrete
/// implementation, such as firebase_repository_flutter.
///
/// The domain layer should depend on this abstract class, and each app can
/// inject the correct implementation depending on the environment, such as
/// web or Flutter.
abstract class ReactiveVersesRepository {
  Future<void> addNewVerse(VerseEntity verse);

  Future<void> deleteVerse(List<String> idList);

  Stream<List<VerseEntity>> verses();

  Future<void> updateVerse(VerseEntity verse);
}
