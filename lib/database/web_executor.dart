import 'package:moor/backends.dart';
import 'package:moor/moor_web.dart';

class Db {
  static QueryExecutor executor() => WebDatabase('user.db');
}