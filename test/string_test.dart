import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:remem_me/l10n.dart';
import 'package:remem_me/util/string.dart';

class MockL10ns extends Mock implements L10ns {}

/// Tests overview bloc by examining state and behaviour
void main() {
  test('countWords', () async {
    const text = 'This is a simple '
        'text with\n 8 words.';
    final length = StringUtil.countWords(text, 'en');
    expect(length, equals(8));
  });
}
