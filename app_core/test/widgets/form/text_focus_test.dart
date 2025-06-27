import 'package:flutter_test/flutter_test.dart';
import 'package:app_core/src/widgets/form/text_focus.dart';

void main() {
  test('TextFocus emits true when a key is added and false when removed', () async {
    final textFocus = TextFocus();
    final values = <bool>[];
    final sub = textFocus.stream.listen(values.add);
    textFocus.addFocusKey('a');
    await Future.delayed(Duration.zero);
    textFocus.removeFocusKey('a');
    await Future.delayed(Duration.zero);
    expect(values, containsAllInOrder([false, true, false]));
    await sub.cancel();
  });

  test('TextFocus does not emit duplicate values', () async {
    final textFocus = TextFocus();
    final values = <bool>[];
    final sub = textFocus.stream.listen(values.add);
    textFocus.addFocusKey('a');
    textFocus.addFocusKey('a');
    textFocus.removeFocusKey('a');
    textFocus.removeFocusKey('a');
    await Future.delayed(Duration.zero);
    expect(values, containsAllInOrder([false, true, false]));
    await sub.cancel();
  });
}

