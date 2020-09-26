import 'dart:html';

import 'package:remem_me/run_app.dart';
import 'package:flutter/cupertino.dart';
import 'package:key_value_store_web/key_value_store_web.dart';
import 'package:todos_repository_local_storage/todos_repository_local_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runBlocLibraryApp(LocalStorageRepository(
    localStorage: KeyValueStorage(
      'remem_me',
      WebKeyValueStore(window.localStorage),
    ),
  ));
}
