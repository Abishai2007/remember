import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

class Tip extends StatelessWidget {
  final Widget child;

  const Tip({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Tooltip(message: L10n.of(context).t8('Tips can be turned off in General Settings'), child: child);
  }
}
