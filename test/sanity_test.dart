import 'package:test/test.dart';
import 'package:verses_repository_core/src/services/id_generator.dart';

void main() {
  group('Sanity test', () {

    test('Test framework should be sane', () async {
      expect(2, lessThan(5));
    });
  });
}
