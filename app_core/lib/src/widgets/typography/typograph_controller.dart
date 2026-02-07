import 'package:flutter/material.dart';

import '../../l10n.dart';
import '../../models/font_type.dart';
import 'text_format_style.dart';

/// Custom TextEditingController that applies Typogram formatting
/// within the text field while keeping the special characters dimmed.
///
/// This controller renders text with Typogram style formatting:
/// - Bold: Use asterisks (*bold*)
/// - Italic: Use hash (#italic#)
/// - Underline: Use underscores (_underline_)
/// - Strikethrough: Use tildes (~strikethrough~)
/// - Small text: Use square brackets [small text]
/// - Link: Use angle brackets <url> or <url|text>
/// - Quote: Begin line with > or |
/// - Bullet list: Begin line with - or •
/// - Escape formatting: Use backslash (\*)
class TypographController extends TextEditingController {
  final String? fontFamily;
  final List<String>? fontFamilyFallback;
  final bool linksEnabled;

  TypographController({
    String text = '',
    this.fontFamily,
    this.fontFamilyFallback,
    this.linksEnabled = false,
  }) : super(text: text);

  // Store last context for cases where we need it
  BuildContext? _lastContext;

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    // Store context for use in other methods
    _lastContext = context;

    // Get the base style from the theme
    TextStyle baseStyle =
        style ?? Theme.of(context).textTheme.bodyMedium ?? const TextStyle();

    // Apply fontFamily and fontFamilyFallback if provided
    if (fontFamily != null) {
      baseStyle = baseStyle.copyWith(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
      );
    }

    // Apply the formatting and return the styled text spans
    return TextSpan(
      children: _buildFormattedTextSpans(text, baseStyle, context),
    );
  }

  // Parse text and apply formatting similar to Typogram
  List<TextSpan> _buildFormattedTextSpans(
      String text, TextStyle baseStyle, BuildContext context) {
    // Special characters that need to be tracked
    const formatChars = {'_', '*', '#', '~', '[', ']', '\\', '>', '-', '•', '|', '{', '}', '<'};

    // Result spans
    List<TextSpan> spans = [];

    // Current style stack (to handle nested styles)
    final styleStack = <TextFormatStyle>[];

    // Temporary storage for current text segment
    StringBuffer currentText = StringBuffer();

    // Track format marker positions
    List<int> markerPositions = [];

    _processText(
      text,
      baseStyle,
      context,
      spans,
      currentText,
      styleStack,
      markerPositions,
      formatChars,
    );

    return spans;
  }

  void _processText(
    String text,
    TextStyle baseStyle,
    BuildContext context,
    List<TextSpan> spans,
    StringBuffer currentText,
    List<TextFormatStyle> styleStack,
    List<int> markerPositions,
    Set<String> formatChars,
  ) {
    int pos = 0;

    // Character by character processing for regular formatting
    while (pos < text.length) {
      final char = text[pos];

      if (_handleEscapeSequence(
        char,
        text,
        pos,
        formatChars,
        currentText,
        spans,
        baseStyle,
        styleStack,
        markerPositions,
        context
      )) {
        pos += 2;
        continue;
      }

      if (formatChars.contains(char)) {
        pos = _processFormatChar(
          char,
          text,
          pos,
          formatChars,
          currentText,
          spans,
          baseStyle,
          styleStack,
          markerPositions,
          context,
        );
      } else {
        // Regular character
        currentText.write(char);
        pos++;
      }
    }

    // Add any remaining text
    if (currentText.isNotEmpty || spans.isEmpty) {
      _addCurrentTextSpan(
          currentText, spans, baseStyle, styleStack, markerPositions);
    }
  }

  bool _handleEscapeSequence(
    String char,
    String text,
    int pos,
    Set<String> formatChars,
    StringBuffer currentText,
    List<TextSpan> spans,
    TextStyle baseStyle,
    List<TextFormatStyle> styleStack,
    List<int> markerPositions,
    BuildContext context,
  ) {
    // Handle escape character
    if (char == '\\' &&
        pos + 1 < text.length &&
        formatChars.contains(text[pos + 1])) {
      // Add any text accumulated so far
      _addCurrentTextSpan(
          currentText, spans, baseStyle, styleStack, markerPositions);

      // Add the backslash with dimmed style
      spans.add(TextSpan(
        text: '\\',
        style: _getDimmedStyle(baseStyle, context),
      ));

      // Add the escaped character as a separate span to ensure it's preserved
      spans.add(TextSpan(
        text: text[pos + 1],
        style: baseStyle,
      ));

      return true;
    }
    return false;
  }

  int _processFormatChar(
    String char,
    String text,
    int pos,
    Set<String> formatChars,
    StringBuffer currentText,
    List<TextSpan> spans,
    TextStyle baseStyle,
    List<TextFormatStyle> styleStack,
    List<int> markerPositions,
    BuildContext context,
  ) {
    int newPos = pos;

    // Check if the character is at the beginning of a line (for quote and bullet)
    bool isAtLineStart = pos == 0 || text[pos - 1] == '\n';

    // Potential format marker
    if (char == '_') {
      markerPositions.add(pos);
      _handleFormatMarker(text, pos, '_', TextFormatStyle.underline,
          styleStack, currentText, spans, baseStyle, markerPositions);
      newPos++;
    } else if (char == '*') {
      markerPositions.add(pos);
      _handleFormatMarker(text, pos, '*', TextFormatStyle.bold, styleStack,
          currentText, spans, baseStyle, markerPositions);
      newPos++;
    } else if (char == '#') {
      markerPositions.add(pos);
      _handleFormatMarker(text, pos, '#', TextFormatStyle.italic,
          styleStack, currentText, spans, baseStyle, markerPositions);
      newPos++;
    } else if (char == '~') {
      markerPositions.add(pos);
      _handleFormatMarker(text, pos, '~', TextFormatStyle.strikethrough,
          styleStack, currentText, spans, baseStyle, markerPositions);
      newPos++;
    } else if (char == '{') {
      newPos = _handleReferenceText(
        text,
        pos,
        currentText,
        spans,
        baseStyle,
        styleStack,
        markerPositions,
        context
      );
    } else if (char == '<') {
      newPos = _handleLink(
        text,
        pos,
        currentText,
        spans,
        baseStyle,
        styleStack,
        markerPositions,
        context
      );
    } else if (char == '[') {
      newPos = _handleSmallText(
        text,
        pos,
        currentText,
        spans,
        baseStyle,
        styleStack,
        markerPositions,
        context
      );
    } else if ((char == '>' || char == '|') && isAtLineStart) {
      // Handle quote marker (both '>' and '|')
      newPos = _handleLineMarker(
        text,
        pos,
        char,
        TextFormatStyle.quote,
        currentText,
        spans,
        baseStyle,
        styleStack,
        markerPositions,
        context
      );
    } else if ((char == '-' || char == '•') && isAtLineStart) {
      // Handle bullet marker (both '-' and '•')
      newPos = _handleLineMarker(
        text,
        pos,
        char,
        TextFormatStyle.bullet,
        currentText,
        spans,
        baseStyle,
        styleStack,
        markerPositions,
        context
      );
    } else {
      // Not a format marker, add as regular text
      currentText.write(char);
      newPos++;
    }

    return newPos;
  }

  int _handleLink(
    String text,
    int pos,
    StringBuffer currentText,
    List<TextSpan> spans,
    TextStyle baseStyle,
    List<TextFormatStyle> styleStack,
    List<int> markerPositions,
    BuildContext context,
  ) {
    // When links are disabled, treat '<' as regular text
    if (!linksEnabled) {
      currentText.write('<');
      return pos + 1;
    }

    // Find end of line
    int endOfLine = text.indexOf('\n', pos);
    if (endOfLine == -1) endOfLine = text.length;

    // Look for closing angle bracket
    int closingAngle = text.indexOf('>', pos + 1);

    if (closingAngle != -1 && closingAngle < endOfLine) {
      final linkContent = text.substring(pos + 1, closingAngle);
      final pipeIndex = linkContent.indexOf('|');
      final linkColor = Theme.of(context).colorScheme.tertiary;

      _addCurrentTextSpan(currentText, spans, baseStyle, styleStack, markerPositions);
      markerPositions.add(pos);

      // Add opening <
      spans.add(TextSpan(
        text: '<',
        style: _getDimmedStyle(baseStyle, context),
      ));

      if (pipeIndex != -1) {
        // <url|text> format
        final url = linkContent.substring(0, pipeIndex);
        final displayText = linkContent.substring(pipeIndex + 1);

        // URL part (dimmed)
        spans.add(TextSpan(
          text: url,
          style: baseStyle.copyWith(
            color: baseStyle.color?.withValues(alpha: 0.5) ?? Colors.grey.withValues(alpha: 0.5),
            fontSize: baseStyle.fontSize != null ? baseStyle.fontSize! * 0.9 : 12.0,
          ),
        ));

        // Pipe separator (dimmed)
        spans.add(TextSpan(
          text: '|',
          style: _getDimmedStyle(baseStyle, context),
        ));

        // Display text (themed, underlined)
        spans.add(TextSpan(
          text: displayText,
          style: baseStyle.copyWith(
            color: linkColor,
            decoration: TextDecoration.underline,
            decorationColor: linkColor,
          ),
        ));
      } else {
        // <url> format - show URL themed
        spans.add(TextSpan(
          text: linkContent,
          style: baseStyle.copyWith(
            color: linkColor,
            decoration: TextDecoration.underline,
            decorationColor: linkColor,
          ),
        ));
      }

      // Add closing >
      markerPositions.add(closingAngle);
      spans.add(TextSpan(
        text: '>',
        style: _getDimmedStyle(baseStyle, context),
      ));

      return closingAngle + 1;
    } else {
      // No closing angle, treat as regular text
      currentText.write('<');
      return pos + 1;
    }
  }

  int _handleSmallText(
    String text,
    int pos,
    StringBuffer currentText,
    List<TextSpan> spans,
    TextStyle baseStyle,
    List<TextFormatStyle> styleStack,
    List<int> markerPositions,
    BuildContext context,
  ) {
    // Small text handling - should NOT work across line breaks

    // Find the end of the current line
    int endOfLine = text.indexOf('\n', pos);
    if (endOfLine == -1) {
      // If there's no newline, use the end of the text
      endOfLine = text.length;
    }

    // Look for closing bracket only within the current line
    int closingBracket = text.indexOf(']', pos + 1);

    // If closing bracket exists AND is before the end of the line
    if (closingBracket != -1 && closingBracket < endOfLine) {
      // It's small text - handle as a complete unit
      _addCurrentTextSpan(
          currentText, spans, baseStyle, styleStack, markerPositions);
      markerPositions.add(pos);

      // Get the content between brackets
      final smallText = text.substring(pos + 1, closingBracket);

      // Add the opening bracket with dimmed style
      spans.add(TextSpan(
        text: '[',
        style: _getDimmedStyle(baseStyle, context),
      ));

      // Add the content with small text style
      spans.add(TextSpan(
        text: smallText,
        style: baseStyle.copyWith(
          fontSize: baseStyle.fontSize != null
              ? baseStyle.fontSize! * 0.8
              : 12.0,
          color: baseStyle.color?.withValues(alpha: 0.64) ?? Colors.grey.withValues(alpha: 0.64),
        ),
      ));

      // Add the closing bracket with dimmed style
      markerPositions.add(closingBracket);
      spans.add(TextSpan(
        text: ']',
        style: _getDimmedStyle(baseStyle, context),
      ));

      return closingBracket + 1;
    } else {
      // No closing bracket within the same line, treat as regular text
      currentText.write('[');
      return pos + 1;
    }
  }

  int _handleReferenceText(
    String text,
    int pos,
    StringBuffer currentText,
    List<TextSpan> spans,
    TextStyle baseStyle,
    List<TextFormatStyle> styleStack,
    List<int> markerPositions,
    BuildContext context,
  ) {
    // Reference text handling - should NOT work across line breaks

    // Find the end of the current line
    int endOfLine = text.indexOf('\n', pos);
    if (endOfLine == -1) {
      // If there's no newline, use the end of the text
      endOfLine = text.length;
    }

    // Look for closing brace only within the current line
    int closingBrace = text.indexOf('}', pos + 1);

    // If closing brace exists AND is before the end of the line
    if (closingBrace != -1 && closingBrace < endOfLine) {
      // It's reference text - handle as a complete unit
      _addCurrentTextSpan(
          currentText, spans, baseStyle, styleStack, markerPositions);
      markerPositions.add(pos);

      // Get the content between braces
      final referenceText = text.substring(pos + 1, closingBrace);

      // Add the opening brace with dimmed style
      spans.add(TextSpan(
        text: '{',
        style: _getDimmedStyle(baseStyle, context),
      ));

      // Add the content with reference text style
      spans.add(TextSpan(
        text: referenceText,
        style: baseStyle.copyWith(
          fontFamily: FontType.Sans.name,
          fontSize: baseStyle.fontSize != null
              ? baseStyle.fontSize! * 0.88
              : 13.0,
          fontWeight: FontWeight.w500,
          color: baseStyle.color, // Maintain parent color
        ),
      ));

      // Add the closing brace with dimmed style
      markerPositions.add(closingBrace);
      spans.add(TextSpan(
        text: '}',
        style: _getDimmedStyle(baseStyle, context),
      ));

      return closingBrace + 1;
    } else {
      // No closing brace within the same line, treat as regular text
      currentText.write('{');
      return pos + 1;
    }
  }

  void _handleFormatMarker(
    String text,
    int pos,
    String marker,
    TextFormatStyle type,
    List<TextFormatStyle> styleStack,
    StringBuffer currentText,
    List<TextSpan> spans,
    TextStyle baseStyle,
    List<int> markerPositions,
  ) {
    // Check if we're opening or closing this format
    if (!styleStack.contains(type)) {
      // Opening a new format
      _addCurrentTextSpan(
          currentText, spans, baseStyle, styleStack, markerPositions);

      // Add the marker with dimmed style
      spans.add(TextSpan(
        text: marker,
        style: _getDimmedStyle(baseStyle, _lastContext),
      ));

      styleStack.add(type);
    } else {
      // Closing an existing format
      _addCurrentTextSpan(
          currentText, spans, baseStyle, styleStack, markerPositions);

      // Add the marker with dimmed style
      spans.add(TextSpan(
        text: marker,
        style: _getDimmedStyle(baseStyle, _lastContext),
      ));

      styleStack.remove(type);
    }
  }

  void _addCurrentTextSpan(
    StringBuffer currentText,
    List<TextSpan> spans,
    TextStyle baseStyle,
    List<TextFormatStyle> styleStack,
    List<int> markerPositions,
  ) {
    if (currentText.isEmpty) return;

    // For regular text with no formatting, create a clean style without decoration
    if (styleStack.isEmpty) {
      // Clone the base style but with null decoration
      TextStyle cleanStyle = TextStyle(
        color: baseStyle.color,
        fontFamily: baseStyle.fontFamily,
        fontSize: baseStyle.fontSize,
        fontWeight: baseStyle.fontWeight,
        fontStyle: baseStyle.fontStyle,
        letterSpacing: baseStyle.letterSpacing,
        height: baseStyle.height,
        textBaseline: baseStyle.textBaseline,
        leadingDistribution: baseStyle.leadingDistribution,
        // Deliberately omit decoration to keep it null
      );

      spans.add(TextSpan(
        text: currentText.toString(),
        style: cleanStyle,
      ));
      currentText.clear();
      return;
    }

    // Apply all active styles for formatted text
    TextStyle currentStyle = baseStyle;

    for (final style in styleStack) {
      switch (style) {
        case TextFormatStyle.bold:
          currentStyle = currentStyle.copyWith(fontWeight: FontWeight.bold);
          break;
        case TextFormatStyle.italic:
          currentStyle = currentStyle.copyWith(fontStyle: FontStyle.italic);
          break;
        case TextFormatStyle.underline:
          currentStyle =
              currentStyle.copyWith(decoration: TextDecoration.underline);
          break;
        case TextFormatStyle.strikethrough:
          currentStyle =
              currentStyle.copyWith(decoration: TextDecoration.lineThrough);
          break;
        case TextFormatStyle.small:
          currentStyle = currentStyle.copyWith(
            fontSize: currentStyle.fontSize != null
                ? currentStyle.fontSize! * 0.8
                : 12.0,
          );
          break;
        case TextFormatStyle.reference:
          currentStyle = currentStyle.copyWith(
            fontFamily: FontType.Sans.name,
            fontSize: currentStyle.fontSize != null
                ? currentStyle.fontSize! * 0.92
                : 13.0,
            fontWeight: FontWeight.w500,
          );
          break;
        case TextFormatStyle.quote:
        case TextFormatStyle.bullet:
          // These styles are not applied in the controller, but kept for completeness
          break;
      }
    }

    spans.add(TextSpan(
      text: currentText.toString(),
      style: currentStyle,
    ));
    currentText.clear();
  }

  TextStyle _getDimmedStyle(TextStyle baseStyle, BuildContext? context) {
    if (context == null) {
      return baseStyle.copyWith(
        color: Colors.grey,
      );
    }

    return baseStyle.copyWith(
      color: Theme.of(context)
          .textTheme
          .bodyMedium
          ?.color
          ?.withValues(alpha: 0.24),
    );
  }

  int _handleLineMarker(
    String text,
    int pos,
    String marker,
    TextFormatStyle type,
    StringBuffer currentText,
    List<TextSpan> spans,
    TextStyle baseStyle,
    List<TextFormatStyle> styleStack,
    List<int> markerPositions,
    BuildContext context,
  ) {
    // Add any accumulated text
    _addCurrentTextSpan(currentText, spans, baseStyle, styleStack, markerPositions);

    // Add the marker character with the same opacity as small text (0.64)
    // instead of the dimmed style (0.24)
    spans.add(TextSpan(
      text: marker,
      style: baseStyle.copyWith(
        fontWeight: FontWeight.bold,
        color: baseStyle.color?.withValues(alpha: 0.64) ?? Colors.grey.withValues(alpha: 0.64),
      ),
    ));

    // Don't add the marker to the style stack, we just want to dim it
    // The line formatting will be handled by the rendering component

    // Add a space after the marker if it exists
    if (pos + 1 < text.length && text[pos + 1] == ' ') {
      spans.add(TextSpan(
        text: ' ',
        style: baseStyle,
      ));
      return pos + 2; // Skip both the marker and the space
    }

    return pos + 1; // Just skip the marker
  }

  /// Helper method to format selected text as a link <url|text>
  void _formatAsLink() {
    final selection = value.selection;
    if (selection.isCollapsed) return;

    final selectedText = value.text.substring(selection.start, selection.end);
    final urlPlaceholder = L10n.current.t8('Typogram.link.urlPlaceholder');
    final formattedText = '<$urlPlaceholder|$selectedText>';

    final newText = value.text.replaceRange(selection.start, selection.end, formattedText);

    // Position cursor at url placeholder to make it easy to replace
    final urlStart = selection.start + 1; // After '<'
    final urlEnd = urlStart + urlPlaceholder.length; // Select url placeholder

    value = TextEditingValue(
      text: newText,
      selection: TextSelection(baseOffset: urlStart, extentOffset: urlEnd),
    );
  }

  /// Helper method to insert a link template at cursor position
  void _insertLink() {
    final TextEditingValue currentValue = value;
    final TextSelection selection = currentValue.selection;
    final int offset = selection.baseOffset;

    final urlPlaceholder = L10n.current.t8('Typogram.link.urlPlaceholder');
    final textPlaceholder = L10n.current.t8('Typogram.link.textPlaceholder');
    final linkTemplate = '<$urlPlaceholder|$textPlaceholder>';

    final String newText = currentValue.text.replaceRange(
      selection.start,
      selection.end,
      linkTemplate,
    );

    // Position cursor at url placeholder to make it easy to replace
    final urlStart = offset + 1; // After '<'
    final urlEnd = urlStart + urlPlaceholder.length; // Select url placeholder

    value = TextEditingValue(
      text: newText,
      selection: TextSelection(baseOffset: urlStart, extentOffset: urlEnd),
    );
  }

  /// Helper method to format selected text with a specific style marker
  void formatSelection(String marker) {
    // Get the current selection
    final selection = value.selection;
    if (selection.isCollapsed) return; // No text selected

    // Get the selected text
    final selectedText = value.text.substring(selection.start, selection.end);

    // Create the new formatted text, handling special case for small text (brackets)
    final String formattedText;
    if (marker == '[') {
      formattedText = '$marker$selectedText]';
    } else {
      formattedText = '$marker$selectedText$marker';
    }

    // Replace the selected text with the formatted text
    final newText = value.text.replaceRange(selection.start, selection.end, formattedText);

    // Create a new selection that maintains cursor position after the formatted text
    final newSelection = TextSelection.collapsed(
      offset: selection.start + formattedText.length,
    );

    // Update the value
    value = TextEditingValue(
      text: newText,
      selection: newSelection,
    );
  }

  /// Build a context menu with Typogram formatting options
  Widget buildContextMenu(
    BuildContext context,
    EditableTextState editableTextState,
  ) {
    // Get the current selection from the editableTextState
    final TextEditingValue textEditingValue = editableTextState.textEditingValue;
    final bool hasSelection = textEditingValue.selection.isValid &&
                             !textEditingValue.selection.isCollapsed;

    // Create a list to hold all menu items
    final List<ContextMenuButtonItem> menuItems = [];

    // Add our custom formatting options first to prioritize them

    // Only add text formatting options when text is selected
    if (hasSelection) {
      // Add formatting options for selected text
      menuItems.addAll([
        ContextMenuButtonItem(
          // Bold - Using standard "B" with optional label for clarity
          label: '𝗯',  // Unicode bold B (more universally recognizable)
          onPressed: () {
            value = textEditingValue;
            formatSelection('*');
          },
        ),
        ContextMenuButtonItem(
          // Italic - Using standard "I" with slant
          label: '𝘪',  // Unicode italic I
          onPressed: () {
            value = textEditingValue;
            formatSelection('#');
          },
        ),
        ContextMenuButtonItem(
          // Underline - Using "U" with underscore
          label: 'ḏ',  // U with combining low line
          onPressed: () {
            value = textEditingValue;
            formatSelection('_');
          },
        ),
        ContextMenuButtonItem(
          // Strikethrough - Using "S" with strikethrough
          label: 'ʉ',  // S with combining strikethrough
          onPressed: () {
            value = textEditingValue;
            formatSelection('~');
          },
        ),
        ContextMenuButtonItem(
          // Small text/verse number - Using universally recognized superscript
          label: '\u2081\u2082',  // A with superscript i (for small)
          onPressed: () {
            value = textEditingValue;
            formatSelection('[');
          },
        ),
      ]);
    }

    // Always add these insertion options regardless of selection
    menuItems.addAll([
      ContextMenuButtonItem(
        // Bullet - Using the actual bullet character
        label: '•…',  // Universal bullet symbol
        onPressed: () => _insertAtCursor('•'),
      ),
      ContextMenuButtonItem(
        // Quote - Using a more recognizable quote symbol
        label: '❝',  // Opening double quote (more recognizable than |)
        onPressed: () => _insertAtCursor('|'),
      ),
      ContextMenuButtonItem(
        // Escape symbol
        label: '#*-',
        onPressed: () => _showEscapeSymbolDialog(context),
      ),
    ]);

    // Link option - only when links are enabled
    if (linksEnabled) {
      menuItems.add(
        ContextMenuButtonItem(
          // Link - Using link icon character
          label: '↗',  // Link emoji
          onPressed: () {
            if (hasSelection) {
              value = textEditingValue;
              _formatAsLink();
            } else {
              _insertLink();
            }
          },
        ),
      );
    }

    // Add standard copy/paste options after our custom options
    menuItems.addAll(editableTextState.contextMenuButtonItems);

    // Build and return the context menu
    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: editableTextState.contextMenuAnchors,
      buttonItems: menuItems,
    );
  }

  /// Insert text at current cursor position
  void _insertAtCursor(String text) {
    final TextEditingValue currentValue = value;
    final TextSelection selection = currentValue.selection;

    // If at start of line or document, just insert the character
    // Otherwise insert a newline before the character
    final int offset = selection.baseOffset;
    String insertText = text;

    // If not at the start of document, check if we need a newline
    if (offset > 0) {
      final String precedingChar = currentValue.text.substring(offset - 1, offset);
      // If not already at the start of a line, add a newline
      if (precedingChar != '\n') {
        insertText = '\n$text';
      }
    }

    // Insert text and add a space after bullets or quotes
    if (text == '•' || text == '|') {
      insertText = '$insertText ';
    }

    final String newText = currentValue.text.replaceRange(
      selection.start,
      selection.end,
      insertText,
    );

    value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(
        offset: selection.baseOffset + insertText.length,
      ),
    );
  }

  /// Show a dialog to insert an escaped symbol
  void _showEscapeSymbolDialog(BuildContext context) {
    // Special characters that can be escaped
    const formatChars = {'_', '*', '#', '~', '[', ']', '\\', '>', '-', '•', '|', '{', '}', '<'};

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(L10n.of(dialogContext).t8('Typogram.escapeSymbol.title')),
          content: Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: formatChars.map((char) {
              return InkWell(
                onTap: () {
                  _insertAtCursor('\\$char');
                  Navigator.of(dialogContext).pop();
                },
                child: Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    border: Border.all(color: Theme.of(dialogContext).dividerColor),
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                  child: Text(
                    char,
                    style: const TextStyle(fontSize: 20.0),
                  ),
                ),
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(L10n.of(dialogContext).t8('Button.cancel')),
            ),
          ],
        );
      },
    );
  }
}
