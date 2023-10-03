import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/widgets/zoom/zoom_cubit.dart';

class ZoomDetector extends StatelessWidget {
  final zoom = di.get<ZoomCubit>();
  final Widget child;

  ZoomDetector({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onScaleStart: (details) {
        zoom.start();
      },
      onScaleUpdate: (details) {
        zoom.update(details);
      },
      onScaleEnd: (details) {
        zoom.end();
      },
      child: child,
    );
  }
}
