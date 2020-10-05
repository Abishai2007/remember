// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'dart:async';
import 'dart:core';

import 'verse_entity.dart';

/// A class that Loads and Persists verses. The data layer of the app.
///
/// How and where it stores the entities should defined in a concrete
/// implementation, such as verses_repository_simple or verses_repository_web.
///
/// The domain layer should depend on this abstract class, and each app can
/// inject the correct implementation depending on the environment, such as
/// web or Flutter.
abstract class VersesRepository {
  /// Loads verses first from File storage. If they don't exist or encounter an
  /// error, it attempts to load the Verses from a Web Client.
  Future<List<VerseEntity>> loadVerses();

  // Persists verses to local disk and the web
  Future saveVerses(List<VerseEntity> verses);
}
