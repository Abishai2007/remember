import 'package:flutter/material.dart';

/// A reusable widget that displays an animated score value with an optional icon.
class AnimatedScoreDisplay extends StatelessWidget {
  /// The score value to animate to
  final int score;

  /// The icon to display next to the score (optional)
  final IconData? icon;

  /// The color of the icon and text
  final Color color;

  /// Text style for the score display
  final TextStyle textStyle;

  /// Animation duration
  final Duration duration;

  /// Space between icon and text
  final double spacing;

  /// Whether this is the top score (for special icon treatment)
  final bool isTopScore;

  const AnimatedScoreDisplay({
    Key? key,
    required this.score,
    this.icon,
    required this.color,
    required this.textStyle,
    this.duration = const Duration(milliseconds: 800),
    this.spacing = 8.0,
    this.isTopScore = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: score),
      duration: duration,
      builder: (context, value, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null)
              Icon(
                isTopScore ? Icons.emoji_events_rounded : icon,
                color: color,
                size: (textStyle.fontSize ?? 24) * 0.8,
              ),
            if (icon != null)
              SizedBox(width: spacing),
            Text(
              value.toString(),
              style: textStyle.copyWith(
                color: color,
              ),
            ),
          ],
        );
      },
    );
  }
}
