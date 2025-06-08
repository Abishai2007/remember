import 'package:flutter/services.dart';

import 'typograph_controller.dart';

/// Custom TextInputFormatter that works with TypographController to implement
/// auto-continuation of bullets and quotes, auto-closing of formatting markers,
/// and auto-spacing after certain characters at the beginning of lines.
class TypographFormatter extends TextInputFormatter {
  /// The controller to work with
  final TypographController controller;

  /// Create a new formatter that works with the given controller
  TypographFormatter(this.controller);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // If selection is changing but not content, we're in a selection process
    if (oldValue.text == newValue.text &&
        (oldValue.selection != newValue.selection)) {
      return newValue;
    }

    // Handle auto-spacing after certain characters at the beginning of lines
    if (oldValue.text.length < newValue.text.length) {
      final result = _handleBeginningLineCharacters(oldValue, newValue);
      if (result != newValue) {
        return result;
      }

      final inserted = newValue.text
          .substring(oldValue.selection.start, newValue.selection.end);

      // Check if a newline was inserted (Enter pressed)
      if (inserted == '\n') {
        return _handleEnterKey(oldValue, newValue);
      }

      // Get the character that was just inserted
      if (inserted.length == 1) {
        final char = inserted.substring(0, 1);

        // Auto-close formatting if needed
        if (char == '*' || char == '_' || char == '#' || char == '~') {
          return _handleAutoClose(oldValue, newValue, char);
        } else if (char == '[' || char == '{') {
          return _handleAutoBracket(oldValue, newValue, char);
        }
      }
    }

    return newValue;
  }

  /// Checks if the position is at the start of a line
  bool _isAtLineStart(String text, int position) {
    return position == 0 || text[position - 1] == '\n';
  }

  /// Returns a RegExp pattern for matching line-starting markers (bullets and quotes)
  RegExp _getLineStartMarkersPattern() {
    return RegExp(r'^(\s*)[-•|>](\s*)');
  }

  /// Handles pressing Enter key - continues bullets and quotes if needed
  TextEditingValue _handleEnterKey(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final cursorPos = oldValue.selection.baseOffset;

    // Can't continue if cursor is at the beginning of text
    if (cursorPos <= 0) return newValue;

    // Find the start of the line the cursor was on
    int lineStart = oldValue.text.lastIndexOf('\n', cursorPos - 1);
    lineStart = lineStart == -1 ? 0 : lineStart + 1;

    // Get the content of the line before the cursor
    final lineBeforeCursor = oldValue.text.substring(lineStart, cursorPos);

    // Check if line starts with bullet or quote marker
    final markerPattern = _getLineStartMarkersPattern();
    final markerMatch = markerPattern.firstMatch(lineBeforeCursor);

    // If no marker found, return normal behavior
    if (markerMatch == null) return newValue;

    // If the line only contains the marker and whitespace,
    // remove the marker (exit the list/quote)
    if (markerMatch.end == lineBeforeCursor.length) {
      // Remove the line break and the marker
      final textBeforeCursor = oldValue.text.substring(0, lineStart);
      final textAfterCursor = oldValue.text.substring(cursorPos);

      return TextEditingValue(
        text: textBeforeCursor + textAfterCursor,
        selection: TextSelection.collapsed(offset: lineStart),
      );
    }

    // Continue the marker
    // Keep the same indentation, marker type, and spacing
    final marker = '${markerMatch.group(1)!}${lineBeforeCursor[markerMatch.group(1)!.length]}${markerMatch.group(2)!}';

    // Insert the marker after the newline
    final newTextBeforeCursor =
        newValue.text.substring(0, newValue.selection.baseOffset);
    final newTextAfterCursor =
        newValue.text.substring(newValue.selection.baseOffset);

    return TextEditingValue(
      text: newTextBeforeCursor + marker + newTextAfterCursor,
      selection: TextSelection.collapsed(
        offset: newValue.selection.baseOffset + marker.length,
      ),
    );
  }

  /// Handles auto-closing of formatting markers (* _ # ~)
  TextEditingValue _handleAutoClose(
      TextEditingValue oldValue, TextEditingValue newValue, String marker) {
    // Only auto-close if:
    // 1. We're not at the end of text
    // 2. We don't have text selected (as that would delete the selection)
    // 3. The next character is a space
    // 4. AND (we're at the beginning of a line OR the previous character is a space)

    // First check for conditions that would prevent auto-closing
    if (newValue.selection.baseOffset == newValue.text.length ||
        newValue.selection.baseOffset != newValue.selection.extentOffset ||
        (newValue.selection.baseOffset < newValue.text.length &&
            newValue.text[newValue.selection.baseOffset] != ' ')) {
      return newValue;
    }

    // Now check for the additional condition: either at beginning of line or preceded by space
    // Need to check position BEFORE the marker was inserted (oldValue)
    // When inserting at position 0, we're at beginning of line
    bool atBeginningOfLine = oldValue.selection.baseOffset == 0 ||
                            (oldValue.selection.baseOffset > 0 &&
                            oldValue.text[oldValue.selection.baseOffset - 1] == '\n');

    // Check if character before insertion point was a space
    bool previousCharIsSpace = oldValue.selection.baseOffset > 0 &&
                              oldValue.text[oldValue.selection.baseOffset - 1] == ' ';

    // Only auto-close if either condition is met
    if (!atBeginningOfLine && !previousCharIsSpace) {
      return newValue;
    }

    // Check if we're adding a second marker right after the first one
    if (newValue.selection.baseOffset >= 2 &&
        newValue.text[newValue.selection.baseOffset - 2] == marker) {
      // User is likely typing a double marker, don't auto-close
      return newValue;
    }

    // The key issue: We need to insert a SECOND marker at the current cursor position
    // Split the text at the cursor
    final beforeCursor = newValue.text.substring(0, newValue.selection.baseOffset);
    final afterCursor = newValue.text.substring(newValue.selection.baseOffset);

    // Create the new text with the same marker inserted at the cursor position
    final newText = beforeCursor + marker + afterCursor;

    // Return text with cursor in same position (between markers)
    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newValue.selection.baseOffset),
    );
  }

  /// Handles auto-closing of square brackets for small text and curly braces for reference text
  TextEditingValue _handleAutoBracket(
    TextEditingValue oldValue,
    TextEditingValue newValue,
    String openingBracket,
  ) {
    // Only auto-close if:
    // 1. We're not at the end of text
    // 2. We don't have text selected (as that would delete the selection)
    // 3. The next character is a space (or we're at the end of text)
    // 4. AND (we're at the beginning of a line OR the previous character is a space)

    // First check for conditions that would prevent auto-closing
    if (newValue.selection.baseOffset == newValue.text.length ||
        newValue.selection.baseOffset != newValue.selection.extentOffset ||
        (newValue.selection.baseOffset < newValue.text.length &&
            newValue.text[newValue.selection.baseOffset] != ' ')) {
      return newValue;
    }

    // Now check for the additional condition: either at beginning of line or preceded by space
    // Need to check position BEFORE the marker was inserted (oldValue)
    // When inserting at position 0, we're at beginning of line
    bool atBeginningOfLine = oldValue.selection.baseOffset == 0 ||
                            (oldValue.selection.baseOffset > 0 &&
                            oldValue.text[oldValue.selection.baseOffset - 1] == '\n');

    // Check if character before insertion point was a space
    bool previousCharIsSpace = oldValue.selection.baseOffset > 0 &&
                              oldValue.text[oldValue.selection.baseOffset - 1] == ' ';

    // Only auto-close if either condition is met
    if (!atBeginningOfLine && !previousCharIsSpace) {
      return newValue;
    }

    // Check if we're adding a second bracket right after the first one (for cases like [[)
    if (newValue.selection.baseOffset >= 2 &&
        newValue.text[newValue.selection.baseOffset - 2] == openingBracket) {
      // User is likely typing a double bracket, don't auto-close
      return newValue;
    }

    // Determine the correct closing bracket
    final closingBracket = openingBracket == '[' ? ']' : '}';

    // Add closing bracket
    final newText = newValue.text.substring(0, newValue.selection.baseOffset) +
        closingBracket +
        newValue.text.substring(newValue.selection.baseOffset);

    // Position the cursor between the brackets
    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(
        offset: newValue.selection.baseOffset,
      ),
    );
  }

  /// Handles auto-spacing after certain characters at the beginning of lines
  TextEditingValue _handleBeginningLineCharacters(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Set of characters that should trigger auto-spacing at the beginning of a line
    final autoSpaceChars = {'•', '-', '|', '>'};

    // Check if a single character was inserted
    if (newValue.text.length == oldValue.text.length + 1 &&
        newValue.selection.baseOffset == oldValue.selection.baseOffset + 1) {

      final insertedCharPos = oldValue.selection.baseOffset;
      if (insertedCharPos >= 0 && insertedCharPos < newValue.text.length) {
        final insertedChar = newValue.text[insertedCharPos];

        // Check if it's one of our target characters
        if (autoSpaceChars.contains(insertedChar)) {
          // Check if it's at the beginning of a line
          bool atLineStart = _isAtLineStart(newValue.text, insertedCharPos);

          if (atLineStart) {
            // Check if there's not already a space after it
            bool noSpaceAfter = insertedCharPos == newValue.text.length - 1 ||
                               newValue.text[insertedCharPos + 1] != ' ';

            if (noSpaceAfter) {
              // Insert a space after the character
              final beforeChar = newValue.text.substring(0, insertedCharPos + 1);
              final afterChar = newValue.text.substring(insertedCharPos + 1);

              return TextEditingValue(
                text: beforeChar + ' ' + afterChar,
                selection: TextSelection.collapsed(offset: insertedCharPos + 2),
              );
            }
          }
        }
      }
    }

    return newValue;
  }
}
