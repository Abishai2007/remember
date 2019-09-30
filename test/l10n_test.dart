import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:remem_me/l10n.dart';
import 'package:remem_me/repository/verse_repository.dart';

class MockVerseRepository extends Mock implements VerseRepository {}

/// Tests L10ns
void main() {
  test('interpolation', () {
    expect(
        L10ns.interpolate('#1 got replaced before #0.', ['FirstParam', 'SecondParam']),
        'SecondParam got replaced before FirstParam.');
  });
}
