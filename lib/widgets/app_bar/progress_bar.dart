import 'package:flutter/material.dart';

import '../../theme.dart';

class ProgressBar extends StatefulWidget {
  const ProgressBar({
    super.key, required this.countWrong, required this.countToGo, required this.countRight,
  });

  final int countWrong;
  final int countToGo;
  final int countRight;

  @override
  State<ProgressBar> createState() => _ProgressBarState();
}

class _ProgressBarState extends State<ProgressBar> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _wrongAnimation;
  late Animation<double> _toGoAnimation;
  late Animation<double> _rightAnimation;

  // Store previous counts to animate from
  int _previousWrong = 0;
  int _previousToGo = 0;
  int _previousRight = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _previousWrong = widget.countWrong;
    _previousToGo = widget.countToGo;
    _previousRight = widget.countRight;

    _updateAnimations();
    // Start the initial animation
    _animationController.forward();
  }

  @override
  void didUpdateWidget(ProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);

    // If counts changed, update the animations
    if (oldWidget.countWrong != widget.countWrong ||
        oldWidget.countToGo != widget.countToGo ||
        oldWidget.countRight != widget.countRight) {

      _previousWrong = oldWidget.countWrong;
      _previousToGo = oldWidget.countToGo;
      _previousRight = oldWidget.countRight;

      _updateAnimations();
      _animationController.forward(from: 0.0);
    }
  }

  void _updateAnimations() {
    _wrongAnimation = Tween<double>(
      begin: _previousWrong.toDouble(),
      end: widget.countWrong.toDouble(),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _toGoAnimation = Tween<double>(
      begin: _previousToGo.toDouble(),
      end: widget.countToGo.toDouble(),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _rightAnimation = Tween<double>(
      begin: _previousRight.toDouble(),
      end: widget.countRight.toDouble(),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          // Safely access animation values with null checks
          final double wrongValue = _wrongAnimation.value;
          final double toGoValue = _toGoAnimation.value;
          final double rightValue = _rightAnimation.value;

          // Get the total for relative proportions
          final double total = wrongValue + toGoValue + rightValue;

          // Handle edge cases
          if (total <= 0) {
            return SizedBox(height: 4); // Empty sized box if values are invalid
          }

          // Use LayoutBuilder to get the exact available width
          return LayoutBuilder(
            builder: (context, constraints) {
              final double availableWidth = constraints.maxWidth;

              // Calculate widths
              final double wrongWidth = availableWidth * (wrongValue / total);
              final double toGoWidth = availableWidth * (toGoValue / total);
              final double rightWidth = availableWidth * (rightValue / total);

              // Instead of using Row with multiple containers, we'll use a Stack with
              // individual containers with selective rounded corners
              return SizedBox(
                height: 4,
                width: availableWidth,
                child: Stack(
                  children: [
                    // Wrong section (red) - rounded on right side only
                    if (wrongValue > 0)
                      Positioned(
                        left: 0,
                        width: wrongWidth,
                        height: 4,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppTheme.dark.colorScheme.tertiary,
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(2),
                              bottomRight: Radius.circular(2),
                            ),
                          ),
                        ),
                      ),

                    // Right section (green) - rounded on left side only
                    if (rightValue > 0)
                      Positioned(
                        right: 0,
                        width: rightWidth,
                        height: 4,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppTheme.dark.colorScheme.secondary,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(2),
                              bottomLeft: Radius.circular(2),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}