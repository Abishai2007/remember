// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'dart:convert';

import 'package:key_value_store/key_value_store.dart';
import 'package:repository_core/repository_core.dart';

/// Loads and saves a List of Verses using a provided KeyValueStore, which works
/// on mobile and web. On mobile, it uses the SharedPreferences package, on web
/// it uses window.localStorage.
///
/// Can be used as it's own repository, or mixed together with other storage
/// solutions, such as the the WebClient, which can be seen in the
/// LocalStorageRepository.
class KeyValueStorage implements VersesRepository {
  final String key;
  final KeyValueStore store;
  final JsonCodec codec;

  const KeyValueStorage(this.key, this.store, [this.codec = json]);

  @override
  Future<List<VerseEntity>> load({ int account }) async {
    return codec
        .decode(store.getString(key))['verses']
        .cast<Map<String, Object>>()
        .map<VerseEntity>(VerseEntity.fromJson)
        .toList(growable: false);
  }

  @override
  Future<bool> save(List<VerseEntity> verses) {
    return store.setString(
      key,
      codec.encode({
        'verses': verses.map((verse) => verse.toJson()).toList(),
      }),
    );
  }

  @override
  Future create(VerseEntity entity) {
    // TODO: implement create
    throw UnimplementedError();
  }

  @override
  Future<VerseEntity> read(int id) {
    // TODO: implement read
    throw UnimplementedError();
  }

  @override
  Future update(VerseEntity entity) {
    // TODO: implement update
    throw UnimplementedError();
  }
}
