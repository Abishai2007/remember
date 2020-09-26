// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'dart:async';
import 'dart:core';

import 'package:meta/meta.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/repository/todos_repository_core.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'verse_web_client.dart';
import 'web_client.dart';

/// A class that glues together our local file storage and web client. It has a
/// clear responsibility: Load Todos and Persist todos.
class VerseLocalStorageRepository implements VerseRepository {
  final VerseRepository localStorage;
  final VerseRepository webClient;

  const VerseLocalStorageRepository({
    @required this.localStorage,
    this.webClient = const VerseWebClient(),
  });

  /// Loads todos first from File storage. If they don't exist or encounter an
  /// error, it attempts to load the Todos from a Web Client.
  @override
  Future<List<Verse>> loadVerses() async {
    try {
      return await localStorage.loadVerses();
    } catch (e) {
      final verses = await webClient.loadVerses();

      await localStorage.saveVerses(verses);

      return verses;
    }
  }

  // Persists todos to local disk and the web
  @override
  Future saveVerses(List<Verse> verses) {
    return Future.wait<dynamic>([
      localStorage.saveVerses(verses),
      webClient.saveVerses(verses),
    ]);
  }
}
