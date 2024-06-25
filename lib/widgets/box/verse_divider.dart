import 'package:flutter/material.dart';

class VerseDivider extends StatelessWidget {
  const VerseDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(
      thickness: 1.0,
      height: 0.0,
      color: color(context),
      indent: 64.0,
      endIndent: 8.0,
    );
  }

  static Color color(BuildContext ctx) {
    return Theme.of(ctx)
        .colorScheme
        .onSurface
        .withOpacity(Theme.of(ctx).brightness == Brightness.dark ? 0.24 : 0.12);
  }
}
