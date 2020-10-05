// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'dart:async';

import 'package:verses_repository_core/verses_repository_core.dart';

/// A class that is meant to represent a Client that would be used to call a Web
/// Service. It is responsible for fetching and persisting Verses to and from the
/// cloud.
///
/// Since we're trying to keep this example simple, it doesn't communicate with
/// a real server but simply emulates the functionality.
class WebClient implements VersesRepository {
  final Duration delay;

  const WebClient([this.delay = const Duration(milliseconds: 3000)]);

  /// Mock that "fetches" some Verses from a "web service" after a short delay
  @override
  Future<List<Verse>> loadVerses() async {
    return Future.delayed(
        delay,
        () => [
              Verse(
                'Joshua 1:8',
                'This Book of the Law shall not depart from your mouth, but you shall meditate on it day and night, so that you may be careful to do according to all that is written in it.'
                    'For then you will make your way prosperous, and then you will have good success.',
                id: 1,
                due: false,
              ),
              Verse(
                'Isaiah 12:1',
                'In that day you will sing:'
                    '“I will praise you, O Lord!'
                    'You were angry with me, but not any more.'
                    'Now you comfort me.',
                id: 2,
                due: false,
              ),
              Verse(
                '1 Kings 18:21',
                'How long will you go limping between two different opinions? '
                'If the Lord is God, follow him;'
                'but if Baal, then follow him.',
                id: 3,
                due: true,
              ),
              Verse(
                'Psalm 16:11',
                'Lord, You will show me the way of life.',
                id: 4,
                due: false,
              ),
              Verse(
                'Luke 23:42',
                'And he said, “Jesus, remember me when you come into your kingdom.”',
                id: 5,
                due: true,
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
