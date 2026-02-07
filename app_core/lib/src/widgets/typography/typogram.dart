import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../models/font_type.dart';
import 'text_format_style.dart';

/// Widget that renders user formatted text
///
/// Formatting rules:
/// - Underline: `_text_`
/// - Bold: `*text*`
/// - Italic: `#text#`
/// - Strikethrough: `~text~`
/// - Small, especially for verse numbers: `[text]`
/// - Reference (a bit smaller, font family Sans, weight medium): `{text}`
/// - Link: `<url>` or `<url|text>` - clickable link, requires onLinkTap callback
/// - Bullet: `- text` or `•text` or `-text` or `• text` (subsequent lines that start with '- ', '-', '• ' or '•' are new bullet points; other lines are continuations of the previous bullet point; empty lines end the list)
/// - Quote: `> text` or `| text` or `|text` or `>text` (subsequent lines are included in the quote; an empty line ends it; leading whitespace is removed)
/// - Paragraph breaks: Use a blank line (two consecutive newlines) to start a new paragraph
/// For escaping special characters, use `\` before the character.
/// Nested formatting is supported, e.g., `*bold #italic# text*`
class Typogram extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final Color? quoteColor;
  final TextAlign textAlign;
  final int? maxLines;
  final TextOverflow overflow;
  final double? lastLineOpacity;
  final void Function(String url)? onLinkTap;
  final bool linksEnabled;

  Typogram({
    super.key,
    required this.text,
    this.style,
    this.quoteColor,
    this.textAlign = TextAlign.start,
    this.maxLines,
    this.overflow = TextOverflow.clip,
    this.lastLineOpacity,
    this.onLinkTap,
    this.linksEnabled = false,
  });

  // Constants for prefix lengths and spacing
  static const _bulletPrefixLength = 2; // Length of both '- ' and '• ' prefixes
  static const _quotePrefixLength = 2;  // Length of both '> ' and '| ' prefixes

  // Paragraph spacing constants
  static const _paragraphBreakSpace = 12.0;
  static const _bulletListBreakSpace = 8.0;
  static const _quoteBreakSpace = 4.0;
  static const _lineBreakSpace = 0.0;

  @override
  Widget build(BuildContext context) {
    final defaultStyle = Theme.of(context).textTheme.bodyMedium ?? const TextStyle();
    final baseStyle = style ?? defaultStyle;

    // Process text with formatting
    List<Widget> content = [];

    // Clear the global style stack at the beginning of each build
    _globalStyleStack.clear();

    // Split text by lines to handle bullets and quotes
    final lines = text.split('\n');

    // --- Last Line Opacity Animation ---
    // When lastLineOpacity is provided, we track line indices to apply opacity
    // animation ONLY to the last revealed line. This enables line-by-line fade-in
    // effects for flashcard reveals.
    //
    // Challenge: Multi-line blocks (bullets/quotes) are parsed as single units,
    // but opacity must be applied at the widget level. Solution: When revealing
    // the last line of a multi-line block, we split it into:
    //   - Lines 1..(N-1): rendered as unified block (already visible)
    //   - Line N: rendered separately with opacity wrapper (currently revealing)
    //
    // See _renderBlockWithAnimation() for implementation details.
    final lastLineIndex = lastLineOpacity != null
        ? lines.lastIndexWhere((line) => line.trim().isNotEmpty)
        : -1;

    int i = 0;
    while (i < lines.length) {
      final line = lines[i];
      
      // Check for bulleted list (both '- ', '-', '• ' and '•')
      if (_hasBulletPrefix(line)) {
        // Check if we're starting a new bullet list
        final isBulletListStart = i == 0 || lines[i-1].trim().isEmpty;

        // Extract content based on prefix type
        final bulletContent = [_removeBulletPrefix(line)];

        // Create a list of bullet points to process
        final List<List<String>> bulletPoints = [bulletContent];

        // Collect all subsequent lines until an empty line is encountered
        int j = i + 1;
        while (j < lines.length && lines[j].trim().isNotEmpty) {
          final currentLine = lines[j];

          // Check if this is a new bullet point
          if (_hasBulletPrefix(currentLine)) {
            // Start a new bullet point with space
            bulletPoints.add([_removeBulletPrefix(currentLine)]);
          } else {
            // This is a continuation of the current bullet point
            // Remove leading whitespace for consistent alignment
            bulletPoints.last.add(currentLine.trim());
          }
          j++;
        }
        
        // Add paragraph break before a bullet list if not already at the start
        if (isBulletListStart && content.isNotEmpty) {
          // Check if we already have a paragraph break
          bool hasParagraphBreak = i > 0 && lines[i-1].trim().isEmpty;

          if (!hasParagraphBreak) {
            content.add(SizedBox(height: _bulletListBreakSpace)); // Add paragraph break
          }
        }

        // Create bullet items for each point
        int currentLineIndex = i;  // Track absolute line position for opacity

        for (int bulletIndex = 0; bulletIndex < bulletPoints.length; bulletIndex++) {
          final bulletPoint = bulletPoints[bulletIndex];

          // Use helper to handle split rendering logic
          content.addAll(_renderBlockWithAnimation(
            lines: bulletPoint,
            currentLineIndex: currentLineIndex,
            lastLineIdx: lastLineIndex,
            buildUnified: (text) => _buildBulletItem(text, baseStyle, context),
            buildContinuation: (text) => _buildBulletContinuation(text, baseStyle, context),
          ));

          currentLineIndex += bulletPoint.length;
        }

        i = j; // Skip the lines we've processed
      }
      // Check for quote (both '> ', '|', '|text' and '>')
      else if (_hasQuotePrefix(line)) {
        final quoteContent = [_removeQuotePrefix(line)];

        // Collect all subsequent lines until an empty line is encountered
        int j = i + 1;
        while (j < lines.length && lines[j].trim().isNotEmpty) {
          final currentLine = lines[j];

          // Process any quote prefixes or continuation lines
          if (_hasQuotePrefix(currentLine)) {
            quoteContent.add(_removeQuotePrefix(currentLine).trim());
          } else {
            quoteContent.add(currentLine.trim());
          }

          j++;
        }
        
        // Add paragraph break before a quote only if it follows an empty line
        // Otherwise, it continues within the current paragraph/bullet point
        final isNewParagraph = i > 0 && lines[i-1].trim().isEmpty;
        if (isNewParagraph && content.isNotEmpty) {
          content.add(SizedBox(height: _quoteBreakSpace)); // Add paragraph break
        }

        // Use helper to handle split rendering logic
        content.addAll(_renderBlockWithAnimation(
          lines: quoteContent,
          currentLineIndex: i,
          lastLineIdx: lastLineIndex,
          buildUnified: (text) => _buildQuote(text, baseStyle, context),
          buildContinuation: (text) => _buildQuoteLine(text, baseStyle, context),
        ));

        i = j; // Skip the lines we've processed
      }
      // Regular text parsing
      else {
        // Handle empty line as paragraph break
        if (line.trim().isEmpty) {
          // Empty line - treat as paragraph break
          if (content.isNotEmpty) {
            content.add(SizedBox(height: _paragraphBreakSpace)); // Larger gap for paragraph break
          }

          i++;
        }
        // Regular line
        else {
          final textWidget = _parseText(line, baseStyle, context);
          // Wrap with opacity if this is the last line
          if (i == lastLineIndex) {
            content.add(Opacity(opacity: lastLineOpacity!, child: textWidget));
          } else {
            content.add(textWidget);
          }
          i++;
        }
      }

      // Add line break if not at the end and not after a paragraph break
      if (i < lines.length && !(i > 0 && lines[i-1].trim().isEmpty)) {
        content.add(SizedBox(height: _lineBreakSpace)); // Small gap for line break
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: content,
    );
  }

  // Single global style stack to maintain formatting across the entire text
  final List<TextFormatStyle> _globalStyleStack = [];

  // Track recognizers so they can be disposed on each rebuild
  final List<TapGestureRecognizer> _recognizers = [];

  // Style transformation map
  static final _styleTransformations = {
    TextFormatStyle.bold: (TextStyle style) =>
        style.copyWith(fontWeight: FontWeight.bold),
    TextFormatStyle.italic: (TextStyle style) =>
        style.copyWith(fontStyle: FontStyle.italic),
    TextFormatStyle.underline: (TextStyle style) =>
        style.copyWith(decoration: TextDecoration.underline),
    TextFormatStyle.strikethrough: (TextStyle style) =>
        style.copyWith(decoration: TextDecoration.lineThrough),
    TextFormatStyle.small: (TextStyle style) =>
        style.copyWith(fontSize: style.fontSize != null ? style.fontSize! * 0.8 : 12.0),
    TextFormatStyle.quote: (TextStyle style) =>
        style.copyWith(color: style.color?.withValues(alpha: 0.64) ?? Colors.grey.withValues(alpha: 0.64)),
    TextFormatStyle.bullet: (TextStyle style) => style, // No special styling for bullet text itself
    TextFormatStyle.reference: (TextStyle style) =>
        style.copyWith(
          fontFamily: FontType.Sans.name, // Sans font family
          fontSize: style.fontSize != null ? style.fontSize! * 0.92 : 13.0, // A bit smaller
          fontWeight: FontWeight.w500, // Medium
        ),
  };

  // Format marker to style mapping
  static final _formatMap = {
    '_': TextFormatStyle.underline,
    '*': TextFormatStyle.bold,
    '#': TextFormatStyle.italic,
    '~': TextFormatStyle.strikethrough,
  };

  // Special characters that need to be tracked
  static const _formatChars = {'_', '*', '#', '~', '[', ']', '\\', '>', '-', '•', '|', '{', '}', '<'};

  /// Renders a multi-line block with last-line opacity animation support.
  ///
  /// This helper handles the complexity of splitting multi-line blocks (bullets/quotes)
  /// when animating the last line's opacity. The challenge is that opacity must be
  /// applied at the widget level, but text parsing happens at the block level.
  ///
  /// Three rendering modes:
  /// 1. Multi-line revealing last: Render lines 1..(N-1) unified, last line separate with opacity
  /// 2. Single-line revealing: Wrap entire block with opacity
  /// 3. Normal: Render entire block unified (no animation)
  ///
  /// Parameters:
  /// - [lines]: The content lines of this block
  /// - [currentLineIndex]: Absolute line position in the document (for opacity tracking)
  /// - [lastLineIdx]: The index of the last non-empty line in the document (for opacity animation)
  /// - [buildUnified]: Function to render all lines as a unified block
  /// - [buildContinuation]: Function to render a single continuation line (without decoration)
  List<Widget> _renderBlockWithAnimation({
    required List<String> lines,
    required int currentLineIndex,
    required int lastLineIdx,
    required Widget Function(String) buildUnified,
    required Widget Function(String) buildContinuation,
  }) {
    final List<Widget> widgets = [];
    final lineCount = lines.length;

    // Check if revealing the last line of this multi-line block
    if (lineCount > 1 &&
        currentLineIndex + lineCount - 1 == lastLineIdx &&
        lastLineOpacity != null) {
      // Mode 1: Split - render lines 1..(N-1) unified + last line separate
      final visibleLines = lines.sublist(0, lineCount - 1);
      widgets.add(buildUnified(visibleLines.join('\n')));

      final lastLine = lines.last;
      widgets.add(Opacity(opacity: lastLineOpacity!, child: buildContinuation(lastLine)));

    } else if (lineCount == 1 &&
               currentLineIndex == lastLineIdx &&
               lastLineOpacity != null) {
      // Mode 2: Wrap - single line being revealed
      widgets.add(Opacity(opacity: lastLineOpacity!, child: buildUnified(lines.join('\n'))));

    } else {
      // Mode 3: Normal - all visible or not being revealed
      widgets.add(buildUnified(lines.join('\n')));
    }

    return widgets;
  }

  // Build a bulleted list item
  Widget _buildBulletItem(String text, TextStyle baseStyle, BuildContext context) {
    // Split the text back into lines to preserve formatting
    final List<String> lines = text.split('\n');

    // Process the first line (the actual bullet point)
    final firstLine = lines.isNotEmpty ? lines.first : '';

    // Process continuation lines - they should be rendered with their additional spaces as padding
    final List<Widget> contentLines = [];
    contentLines.add(_parseText(firstLine, baseStyle, context));

    // Add continuation lines with preserved padding (additional spaces)
    if (lines.length > 1) {
      for (int i = 1; i < lines.length; i++) {
        contentLines.add(
          Padding(
            padding: const EdgeInsets.only(top: 0), // Space between lines
            child: _parseText(lines[i], baseStyle, context),
          ),
        );
      }
    }

    return Padding(
      padding: const EdgeInsets.only(top: 2), // Match quote's vertical spacing
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(right: 8, top: 2, bottom: 2),
            child: Text('•', style: baseStyle),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2), // Match quote's content padding
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: contentLines,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Build a bullet continuation line (without bullet marker, just indented)
  Widget _buildBulletContinuation(String text, TextStyle baseStyle, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 2, left: 8 + 8), // Match bullet item's left margin (marker + spacing)
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: _parseText(text, baseStyle, context),
      ),
    );
  }

  // Build a single quote line (with vertical bar decoration)
  Widget _buildQuoteLine(String text, TextStyle baseStyle, BuildContext context) {
    final color = quoteColor ?? baseStyle.color?.withValues(alpha: 0.64) ?? Colors.grey.withValues(alpha: 0.64);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 3,
            margin: const EdgeInsets.only(right: 8, top: 2, bottom: 2),
            decoration: BoxDecoration(
              color: baseStyle.color?.withValues(alpha: 0.38) ?? Colors.grey.withValues(alpha: 0.38),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: _parseText(text, baseStyle.copyWith(color: color), context),
            ),
          ),
        ],
      ),
    );
  }

  // Build a quote (multi-line unified block)
  Widget _buildQuote(String text, TextStyle baseStyle, BuildContext context) {
    final color = quoteColor ?? baseStyle.color?.withValues(alpha: 0.64) ?? Colors.grey.withValues(alpha: 0.64);

    // Split the text back into lines to preserve formatting
    final List<String> lines = text.split('\n');

    // Process all lines, preserving their additional spaces as padding
    final List<Widget> contentLines = [];

    for (int i = 0; i < lines.length; i++) {
      contentLines.add(
        i > 0
            ? Padding(
                padding: const EdgeInsets.only(top: 0), // Space between lines
                child: _parseText(lines[i], baseStyle.copyWith(color: color), context),
              )
            : _parseText(lines[i], baseStyle.copyWith(color: color), context),
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 3,
            margin: const EdgeInsets.only(right: 8, top: 2, bottom: 2),
            decoration: BoxDecoration(
              color: baseStyle.color?.withValues(alpha: 0.38) ?? Colors.grey.withValues(alpha: 0.38),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: contentLines,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Parse text with inline formatting
  Widget _parseText(String text, TextStyle baseStyle, BuildContext context) {
    // Parse the text and build the TextSpans
    final List<TextSpan> spans = _parseFormattedText(text, baseStyle, context);

    // Get the textScaler from MediaQuery to apply text scaling
    final textScaler = MediaQuery.of(context).textScaler;

    // Wrap RichText in a SizedBox.expand to make it take full width
    return RichText(
      text: TextSpan(children: spans),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      textScaler: textScaler, // Apply the textScaler from MediaQuery
    );
  }

  TapGestureRecognizer _createTapRecognizer(String url) {
    final recognizer = TapGestureRecognizer()..onTap = () => onLinkTap!(url);
    _recognizers.add(recognizer);
    return recognizer;
  }

  List<TextSpan> _parseFormattedText(String text, TextStyle baseStyle, BuildContext context) {
    for (final r in _recognizers) { r.dispose(); }
    _recognizers.clear();

    final linkColor = Theme.of(context).colorScheme.tertiary;

    // Result spans
    List<TextSpan> spans = [];

    // Current position in text
    int pos = 0;

    // Temporary storage for current text segment
    StringBuffer currentText = StringBuffer();

    while (pos < text.length) {
      final char = text[pos];

      // Handle escape character
      if (char == '\\' && pos + 1 < text.length && _formatChars.contains(text[pos + 1])) {
        currentText.write(text[pos + 1]);
        pos += 2;
        continue;
      }

      // Handle format markers
      if (_formatChars.contains(char)) {
        // Check if it's a standard format marker
        if (_formatMap.containsKey(char)) {
          _handleFormatMarker(
            text,
            pos,
            char,
            _formatMap[char]!,
            _globalStyleStack,
            currentText,
            spans,
            baseStyle
          );
        } else if (char == '<') {
          // When links are disabled, treat '<' as regular text
          if (!linksEnabled) {
            currentText.write(char);
            pos++;
            continue;
          }
          // Check for Slack-style link: <url|text> or <url>
          int closingAngle = text.indexOf('>', pos + 1);
          if (closingAngle != -1) {
            final linkContent = text.substring(pos + 1, closingAngle);
            final pipeIndex = linkContent.indexOf('|');

            _addCurrentTextSpan(currentText, spans, baseStyle, _globalStyleStack);

            if (pipeIndex != -1) {
              // <url|text> format
              final url = linkContent.substring(0, pipeIndex);
              final displayText = linkContent.substring(pipeIndex + 1);

              spans.add(TextSpan(
                text: displayText,
                style: baseStyle.copyWith(
                  color: linkColor,
                  decoration: TextDecoration.underline,
                  decorationColor: linkColor,
                ),
                recognizer: onLinkTap != null ? _createTapRecognizer(url) : null,
              ));
            } else {
              // <url> format - display URL itself
              spans.add(TextSpan(
                text: linkContent,
                style: baseStyle.copyWith(
                  color: linkColor,
                  decoration: TextDecoration.underline,
                  decorationColor: linkColor,
                ),
                recognizer: onLinkTap != null ? _createTapRecognizer(linkContent) : null,
              ));
            }
            pos = closingAngle + 1;
            continue;
          }
        } else if (char == '[') {
          // Small text handling
          int closingBracket = text.indexOf(']', pos + 1);
          if (closingBracket != -1) {
            // It's small text - handle as a complete unit that MUST have closing bracket
            _addCurrentTextSpan(currentText, spans, baseStyle, _globalStyleStack);

            spans.add(TextSpan(
              text: text.substring(pos + 1, closingBracket),
              style: baseStyle.copyWith(
                fontSize: baseStyle.fontSize != null
                    ? baseStyle.fontSize! * 0.8
                    : 12.0,
                color: baseStyle.color?.withValues(alpha: 0.64) ?? Colors.grey.withValues(alpha: 0.64),
              ),
            ));
            pos = closingBracket + 1; // Skip past the closing bracket
            continue;
          } else {
            // No closing bracket, treat as regular text
            currentText.write(char);
          }
        } else if (char == '{') {
          // todo: work across multiple lines
          // Reference text which should be handled like small text
          int closingBrace = text.indexOf('}', pos + 1);
          if (closingBrace != -1) {
            // It's reference text - handle as a complete unit that MUST have closing brace
            _addCurrentTextSpan(currentText, spans, baseStyle, _globalStyleStack);

            // Calculate the scaling factor for the reference text
            final scaleFactor = 0.88; // The reference text is 88% of the original size
            final originalFontSize = baseStyle.fontSize ?? 14.0; // Default font size if none is specified

            // To maintain consistent line spacing, we need to adjust the height
            // When font size is reduced, we need to increase the height proportionally
            // to maintain the same total line height (fontSize * height)
            final adjustedHeight = baseStyle.height != null
                ? baseStyle.height! / scaleFactor  // Scale height inversely to font size
                : 1.2 / scaleFactor; // Use default height scaled inversely

            spans.add(TextSpan(
              text: text.substring(pos + 1, closingBrace),
              style: baseStyle.copyWith(
                fontFamily: FontType.Sans.name,
                fontSize: originalFontSize * scaleFactor,
                fontWeight: FontWeight.w500,
                color: baseStyle.color, // Maintain parent color
                height: adjustedHeight, // Adjusted height to maintain consistent line spacing
              ),
            ));
            pos = closingBrace + 1; // Skip past the closing brace
            continue;
          } else {
            // No closing brace, treat as regular text
            currentText.write(char);
          }
        } else {
          // Not a format marker, add as regular text
          currentText.write(char);
        }
      } else {
        // Regular character
        currentText.write(char);
      }

      pos++;
    }

    // Add any remaining text
    if (currentText.isNotEmpty || spans.isEmpty) {
      _addCurrentTextSpan(currentText, spans, baseStyle, _globalStyleStack);
    }

    return spans;
  }

  void _handleFormatMarker(
    String text,
    int pos,
    String marker,
    TextFormatStyle type,
    List<TextFormatStyle> styleStack,
    StringBuffer currentText,
    List<TextSpan> spans,
    TextStyle baseStyle) {
    // Check if we're opening or closing this format
    if (!styleStack.contains(type)) {
      // Opening a new format
      _addCurrentTextSpan(currentText, spans, baseStyle, styleStack);
      styleStack.add(type);
    } else {
      // Closing an existing format
      _addCurrentTextSpan(currentText, spans, baseStyle, styleStack);
      styleStack.remove(type);
    }
  }

  void _addCurrentTextSpan(
    StringBuffer currentText,
    List<TextSpan> spans,
    TextStyle baseStyle,
    List<TextFormatStyle> styleStack,
  ) {
    if (currentText.isEmpty) return;

    // Apply all active styles using a more concise approach
    TextStyle currentStyle = baseStyle;

    // Apply each active style transformation
    for (final style in styleStack) {
      currentStyle = _styleTransformations[style]!(currentStyle);
    }

    spans.add(TextSpan(text: currentText.toString(), style: currentStyle));
    currentText.clear();
  }

  // Helper methods for detecting formatting prefixes
  bool _hasBulletPrefix(String line) {
    return line.startsWith('- ') || line.startsWith('• ') ||
           (line.startsWith('-') && !line.startsWith('- ')) ||
           (line.startsWith('•') && !line.startsWith('• '));
  }

  bool _hasQuotePrefix(String line) {
    return line.startsWith('> ') || line.startsWith('| ') ||
           (line.startsWith('|') && !line.startsWith('| ')) ||
           (line.startsWith('>') && !line.startsWith('> '));
  }

  // Get content after removing the prefix
  String _removeBulletPrefix(String line) {
    if ((line.startsWith('-') && !line.startsWith('- ')) ||
        (line.startsWith('•') && !line.startsWith('• '))) {
      return line.substring(1); // Handle '-' or '•' without space
    } else {
      return line.substring(_bulletPrefixLength);
    }
  }

  String _removeQuotePrefix(String line) {
    if ((line.startsWith('|') && !line.startsWith('| ')) ||
        (line.startsWith('>') && !line.startsWith('> '))) {
      return line.substring(1); // Handle '|' or '>' without space
    } else {
      return line.substring(_quotePrefixLength);
    }
  }
}
