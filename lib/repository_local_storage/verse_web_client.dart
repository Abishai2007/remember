// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'dart:async';

import 'package:remem_me/models/models.dart';
import 'package:remem_me/repository/todos_repository_core.dart';
import 'package:remem_me/repository/verse_repository.dart';

/// A class that is meant to represent a Client that would be used to call a Web
/// Service. It is responsible for fetching and persisting Todos to and from the
/// cloud.
///
/// Since we're trying to keep this example simple, it doesn't communicate with
/// a real server but simply emulates the functionality.
class VerseWebClient implements VerseRepository {
  final Duration delay;

  const VerseWebClient([this.delay = const Duration(milliseconds: 3000)]);

  /// Mock that "fetches" some Todos from a "web service" after a short delay
  @override
  Future<List<Verse>> loadVerses() async {
    return Future.delayed(
        delay,
        () => [
              Verse(
                  42,
                  'Ref',
                  'Passage', 
              ),
            ]);
  }

  /// Mock that returns true or false for success or failure. In this case,
  /// it will "Always Succeed"
  @override
  Future<bool> saveVerses(List<Verse> verses) async {
    return Future.value(true);
  }
}
