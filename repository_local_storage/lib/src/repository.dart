// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'dart:async';
import 'dart:core';

import 'package:meta/meta.dart';
import 'package:verses_repository_core/verses_repository_core.dart';
import 'web_client.dart';

/// A class that glues together our local file storage and web client. It has a
/// clear responsibility: Load Verses and Persist verses.
class LocalStorageRepository implements VersesRepository {
  final VersesRepository localStorage;
  final VersesRepository webClient;

  const LocalStorageRepository({
    @required this.localStorage,
    this.webClient = const WebClient(),
  });

  /// Loads verses first from File storage. If they don't exist or encounter an
  /// error, it attempts to load the Verses from a Web Client.
  @override
  Future<List<VerseEntity>> loadVerses() async {
    try {
      return await localStorage.loadVerses();
    } catch (e) {
      final verses = await webClient.loadVerses();

      await localStorage.saveVerses(verses);

      return verses;
    }
  }

  // Persists verses to local disk and the web
  @override
  Future saveVerses(List<VerseEntity> verses) {
    return Future.wait<dynamic>([
      localStorage.saveVerses(verses),
      webClient.saveVerses(verses),
    ]);
  }
}
