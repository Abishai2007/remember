import 'package:snowflake/snowflake.dart';

class IdUtil {
  static final worker = idWorker(config(1,2,1288834974657));

  static String generate() {
    return worker.generate().toString();
  }
}