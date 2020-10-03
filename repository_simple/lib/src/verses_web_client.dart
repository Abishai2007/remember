// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'dart:async';

import 'package:repository_core/repository_core.dart';

/// A class that is meant to represent a Client that would be used to call a Web
/// Service. It is responsible for fetching and persisting Verses to and from the
/// cloud.
///
/// Since we're trying to keep this example simple, it doesn't communicate with
/// a real server but simply emulates the functionality.
class VersesWebClient implements VersesRepository {
  final Duration delay;

  const VersesWebClient([this.delay = const Duration(milliseconds: 3000)]);

  /// Mock that "fetches" some Verses from a "web service" after a short delay
  @override
  Future<List<Verse>> loadVerses() async {
    return Future.delayed(
        delay,
        () => [
              Verse(
                '1 Kings 18:21',
                '''
                  How long will you go limping between two different opinions? 
                  If the Lord is God, follow him; 
                  but if Baal, then follow him.
                ''',
              ),
              Verse(
                'Joshua 1:9',
                '''
                  Have I not commanded you? Be strong and courageous. 
                  Do not be frightened, and do not be dismayed, 
                  for the Lord your God is with you wherever you go.
                ''',
              ),
              Verse(
                'Joshua 1:8',
                '''
                  This Book of the Law shall not depart from your mouth, 
                  but you shall meditate on it day and night, 
                  so that you may be careful to do according to all that is written in it. 
                  For then you will make your way prosperous, 
                  and then you will have good success.
                ''',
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
