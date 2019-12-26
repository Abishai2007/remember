import 'package:moor_flutter/moor_flutter.dart';

class Db {
  static QueryExecutor executor() =>
      FlutterQueryExecutor.inDatabaseFolder(path: 'user.db');
}