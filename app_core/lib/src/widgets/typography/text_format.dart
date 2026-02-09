import 'package:flutter/painting.dart';

/// Enum to track text formatting styles for Typogram and Typograph
enum TextFormatStyle {
  bold,
  italic,
  underline,
  strikethrough,
  small,
  quote,
  bullet,
  reference,
}

/// Characters that trigger format parsing.
const textFormatChars = {'_', '*', '#', '~', '[', ']', '\\', '>', '-', '•', '|', '{', '}', '<'};

/// Maps single-char format markers to their TextFormatStyle.
const textFormatMap = {
  '_': TextFormatStyle.underline,
  '*': TextFormatStyle.bold,
  '#': TextFormatStyle.italic,
  '~': TextFormatStyle.strikethrough,
};

/// Result of parsing a `<url>` or `<url|text>` link.
class ParsedLink {
  final String url;
  final String displayText;
  final bool hasPipe;
  final int closingAngleIndex;

  const ParsedLink({
    required this.url,
    required this.displayText,
    required this.hasPipe,
    required this.closingAngleIndex,
  });

  /// Parse link at [pos] (the `<`). Returns null if no closing `>` found
  /// (bounded by optional [endBoundary]).
  static ParsedLink? tryParse(String text, int pos, {int? endBoundary}) {
    final searchEnd = endBoundary ?? text.length;
    final closingAngle = text.indexOf('>', pos + 1);
    if (closingAngle == -1 || closingAngle >= searchEnd) return null;

    final linkContent = text.substring(pos + 1, closingAngle);
    final pipeIndex = linkContent.indexOf('|');

    if (pipeIndex != -1) {
      return ParsedLink(
        url: linkContent.substring(0, pipeIndex),
        displayText: linkContent.substring(pipeIndex + 1),
        hasPipe: true,
        closingAngleIndex: closingAngle,
      );
    }
    return ParsedLink(
      url: linkContent,
      displayText: linkContent,
      hasPipe: false,
      closingAngleIndex: closingAngle,
    );
  }
}

/// Applies inline format [styles] to [baseStyle], correctly combining
/// multiple decorations (e.g. underline + strikethrough).
TextStyle applyInlineStyles(TextStyle baseStyle, List<TextFormatStyle> styles) {
  TextStyle result = baseStyle;
  final decorations = <TextDecoration>[];
  if (baseStyle.decoration != null && baseStyle.decoration != TextDecoration.none) {
    decorations.add(baseStyle.decoration!);
  }
  for (final style in styles) {
    switch (style) {
      case TextFormatStyle.bold:
        result = result.copyWith(fontWeight: FontWeight.bold);
      case TextFormatStyle.italic:
        result = result.copyWith(fontStyle: FontStyle.italic);
      case TextFormatStyle.underline:
        decorations.add(TextDecoration.underline);
      case TextFormatStyle.strikethrough:
        decorations.add(TextDecoration.lineThrough);
      default:
        break;
    }
  }
  if (decorations.isNotEmpty) {
    result = result.copyWith(decoration: TextDecoration.combine(decorations));
  }
  return result;
}

/// Standard link display-text style (themed color, underline).
/// Preserves any existing decorations from [baseStyle] (e.g. strikethrough).
TextStyle linkDisplayTextStyle(TextStyle baseStyle, Color linkColor) {
  final existing = baseStyle.decoration;
  final decoration = existing != null && existing != TextDecoration.none
      ? TextDecoration.combine([existing, TextDecoration.underline])
      : TextDecoration.underline;
  return baseStyle.copyWith(
    color: linkColor,
    decoration: decoration,
    decorationColor: linkColor,
  );
}

