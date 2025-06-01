import 'package:app_core/src/widgets/typography/typograph_controller.dart';
import 'package:app_core/src/widgets/typography/typograph_formatter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TypographFormatter', () {
    late TypographController controller;
    late TypographFormatter formatter;

    setUp(() {
      controller = TypographController();
      formatter = TypographFormatter(controller);
    });

    group('Auto-formatting behavior', () {
      test('Does not modify normal text input', () {
        final oldValue = TextEditingValue(
          text: 'Hello',
          selection: TextSelection.collapsed(offset: 5),
        );

        final newValue = TextEditingValue(
          text: 'Hello world',
          selection: TextSelection.collapsed(offset: 11),
        );

        final result = formatter.formatEditUpdate(oldValue, newValue);

        // No special formatting should be applied
        expect(result.text, 'Hello world');
        expect(result.selection.baseOffset, 11);
      });

      test('Does nothing when only selection changes', () {
        // Initial state
        final oldValue = TextEditingValue(
          text: 'Some text',
          selection: TextSelection.collapsed(offset: 4),
        );

        // New state with only selection changed
        final newValue = TextEditingValue(
          text: 'Some text',
          selection: TextSelection.collapsed(offset: 6),
        );

        // Format the update
        final result = formatter.formatEditUpdate(oldValue, newValue);

        // Should not modify anything
        expect(result.text, 'Some text');
        expect(result.selection.baseOffset, 6);
      });
    });

    group('Auto-continuation of bullets and quotes', () {
      test('Continues bullet point on Enter', () {
        // Initial state with cursor at end of bulleted line
        final oldValue = TextEditingValue(
          text: '- Bullet point',
          selection: TextSelection.collapsed(offset: 14),
        );

        // New state after pressing Enter
        final newValue = TextEditingValue(
          text: '- Bullet point\n',
          selection: TextSelection.collapsed(offset: 15),
        );

        // Format the update
        final result = formatter.formatEditUpdate(oldValue, newValue);

        // Should add a new bullet on the next line
        expect(result.text, '- Bullet point\n- ');
        expect(result.selection.baseOffset, 17);
      });

      test('Continues bullet point with spacing preserved', () {
        // Initial state with cursor at end of bulleted line with 2 spaces after bullet
        final oldValue = TextEditingValue(
          text: '-  Bullet point',
          selection: TextSelection.collapsed(offset: 15),
        );

        // New state after pressing Enter
        final newValue = TextEditingValue(
          text: '-  Bullet point\n',
          selection: TextSelection.collapsed(offset: 16),
        );

        // Format the update
        final result = formatter.formatEditUpdate(oldValue, newValue);

        // Should preserve the same spacing after the bullet
        expect(result.text, '-  Bullet point\n-  ');
        expect(result.selection.baseOffset, 19);
      });

      test('Continues indented bullet point', () {
        // Initial state with cursor at end of indented bulleted line
        final oldValue = TextEditingValue(
          text: '  - Indented bullet',
          selection: TextSelection.collapsed(offset: 19),
        );

        // New state after pressing Enter
        final newValue = TextEditingValue(
          text: '  - Indented bullet\n',
          selection: TextSelection.collapsed(offset: 20),
        );

        // Format the update
        final result = formatter.formatEditUpdate(oldValue, newValue);

        // Should keep the same indentation level
        expect(result.text, '  - Indented bullet\n  - ');
        expect(result.selection.baseOffset, 24);
      });

      test('Continues quote on Enter', () {
        // Initial state with cursor at end of quote line
        final oldValue = TextEditingValue(
          text: '> Quote line',
          selection: TextSelection.collapsed(offset: 12),
        );

        // New state after pressing Enter
        final newValue = TextEditingValue(
          text: '> Quote line\n',
          selection: TextSelection.collapsed(offset: 13),
        );

        // Format the update
        final result = formatter.formatEditUpdate(oldValue, newValue);

        // Should add a new quote marker on the next line
        expect(result.text, '> Quote line\n> ');
        expect(result.selection.baseOffset, 15);
      });

      test('Handles Enter on empty bullet list item', () {
        // Initial state with cursor after an empty bullet
        final oldValue = TextEditingValue(
          text: '- First bullet\n- ',
          selection: TextSelection.collapsed(offset: 16),
        );

        // New state after pressing Enter
        final newValue = TextEditingValue(
          text: '- First bullet\n- \n',
          selection: TextSelection.collapsed(offset: 17),
        );

        // Format the update
        final result = formatter.formatEditUpdate(oldValue, newValue);

        // The actual behavior preserves the empty bullet line
        expect(result.text, '- First bullet\n- \n');
        expect(result.selection.baseOffset, 17);
      });

      test('Exits quote when Enter pressed on empty quote', () {
        // Initial state with cursor after an empty quote
        final oldValue = TextEditingValue(
          text: '> First quote\n> ',
          selection: TextSelection.collapsed(offset: 16),
        );

        // New state after pressing Enter
        final newValue = TextEditingValue(
          text: '> First quote\n> \n',
          selection: TextSelection.collapsed(offset: 17),
        );

        // Format the update
        final result = formatter.formatEditUpdate(oldValue, newValue);

        // The formatter removes the empty quote line
        expect(result.text, '> First quote\n');
        expect(result.selection.baseOffset, 14);
      });
    });

    group('Auto-closing of formatting markers', () {
      test('Should auto-close when at beginning of line and next char is space', () {
        // Setup: empty text with cursor at beginning, inserting a marker
        final oldValue = TextEditingValue(
          text: ' text',
          selection: TextSelection.collapsed(offset: 0),
        );
        final newValue = TextEditingValue(
          text: '* text',
          selection: TextSelection.collapsed(offset: 1),
        );

        final result = formatter.formatEditUpdate(oldValue, newValue);

        // Should insert closing marker
        expect(result.text, '** text');
        // Cursor should be positioned between the markers
        expect(result.selection.baseOffset, 1);
      });

      test('Should auto-close when previous char is space and next char is space', () {
        // Setup: text with spaces around cursor, inserting a marker
        final oldValue = TextEditingValue(
          text: 'text  more',
          selection: TextSelection.collapsed(offset: 5),
        );
        final newValue = TextEditingValue(
          text: 'text * more',
          selection: TextSelection.collapsed(offset: 6),
        );

        final result = formatter.formatEditUpdate(oldValue, newValue);

        // Should insert closing marker
        expect(result.text, 'text ** more');
        // Cursor should be positioned between the markers
        expect(result.selection.baseOffset, 6);
      });

      test('Should not auto-close when previous char is not space and not at beginning', () {
        // Setup: text with only space after cursor, inserting a marker
        final oldValue = TextEditingValue(
          text: 'text space',
          selection: TextSelection.collapsed(offset: 4),
        );
        final newValue = TextEditingValue(
          text: 'text* space',
          selection: TextSelection.collapsed(offset: 5),
        );

        final result = formatter.formatEditUpdate(oldValue, newValue);

        // Should NOT insert closing marker
        expect(result.text, 'text* space');
        expect(result.selection.baseOffset, 5);
      });

      test('Should not auto-close when next char is not a space', () {
        // Setup: text with no space after cursor, inserting a marker
        final oldValue = TextEditingValue(
          text: ' text',
          selection: TextSelection.collapsed(offset: 0),
        );
        final newValue = TextEditingValue(
          text: '*text',
          selection: TextSelection.collapsed(offset: 1),
        );

        final result = formatter.formatEditUpdate(oldValue, newValue);

        // Should NOT insert closing marker
        expect(result.text, '*text');
        expect(result.selection.baseOffset, 1);
      });

      test('Should not auto-close when at end of text', () {
        // Setup: text with cursor at end, inserting a marker
        final oldValue = TextEditingValue(
          text: 'text',
          selection: TextSelection.collapsed(offset: 4),
        );
        final newValue = TextEditingValue(
          text: 'text*',
          selection: TextSelection.collapsed(offset: 5),
        );

        final result = formatter.formatEditUpdate(oldValue, newValue);

        // Should NOT insert closing marker
        expect(result.text, 'text*');
        expect(result.selection.baseOffset, 5);
      });

      test('Should not auto-close when text is selected', () {
        // Setup: text with selection, inserting a marker
        final oldValue = TextEditingValue(
          text: 'text selection',
          selection: TextSelection(baseOffset: 5, extentOffset: 14),
        );
        final newValue = TextEditingValue(
          text: 'text *',
          selection: TextSelection.collapsed(offset: 6),
        );

        final result = formatter.formatEditUpdate(oldValue, newValue);

        // Should NOT insert closing marker
        expect(result.text, 'text *');
        expect(result.selection.baseOffset, 6);
      });

      test('Should not auto-close when adding a second marker', () {
        // Setup: text with one marker already, inserting another marker
        final oldValue = TextEditingValue(
          text: 'text * space',
          selection: TextSelection.collapsed(offset: 6),
        );
        final newValue = TextEditingValue(
          text: 'text ** space',
          selection: TextSelection.collapsed(offset: 7),
        );

        final result = formatter.formatEditUpdate(oldValue, newValue);

        // Should NOT insert closing marker
        expect(result.text, 'text ** space');
        expect(result.selection.baseOffset, 7);
      });

      test('Should auto-close other formatting markers (_, #, ~)', () {
        // Test for underscore
        final oldValue1 = TextEditingValue(
          text: ' text',
          selection: TextSelection.collapsed(offset: 0),
        );
        final newValue1 = TextEditingValue(
          text: '_ text',
          selection: TextSelection.collapsed(offset: 1),
        );
        final result1 = formatter.formatEditUpdate(oldValue1, newValue1);
        expect(result1.text, '__ text');
        expect(result1.selection.baseOffset, 1);

        // Test for hash
        final oldValue2 = TextEditingValue(
          text: ' text',
          selection: TextSelection.collapsed(offset: 0),
        );
        final newValue2 = TextEditingValue(
          text: '# text',
          selection: TextSelection.collapsed(offset: 1),
        );
        final result2 = formatter.formatEditUpdate(oldValue2, newValue2);
        expect(result2.text, '## text');
        expect(result2.selection.baseOffset, 1);

        // Test for tilde
        final oldValue3 = TextEditingValue(
          text: ' text',
          selection: TextSelection.collapsed(offset: 0),
        );
        final newValue3 = TextEditingValue(
          text: '~ text',
          selection: TextSelection.collapsed(offset: 1),
        );
        final result3 = formatter.formatEditUpdate(oldValue3, newValue3);
        expect(result3.text, '~~ text');
        expect(result3.selection.baseOffset, 1);
      });
    });
  });
}
