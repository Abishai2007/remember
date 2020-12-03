
import 'package:repository_core/repository_core.dart';
import 'package:http/http.dart' as http;


abstract class EntitiesRepositoryHttp<T extends Entity>
    implements EntitiesRepository<T> {
  final String path;
  final delay = const Duration(milliseconds: 3000);

  EntitiesRepositoryHttp(this.path);

  @override
  Future<List<T>> load() async {
    var url = 'http://127.0.0.1';
    var response = await http.get(url);
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');

    return Future.delayed(
        delay,
    () => sample());
  }

  @override
  Future<bool> save(List<T> entities) async {
    return Future.value(true);
  }

  List<T> sample() {
    return [];
  }
}
