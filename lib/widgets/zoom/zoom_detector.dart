import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/widgets/zoom/zoom_cubit.dart';

class ZoomDetector extends StatelessWidget {
  static final _log = Logger('ZoomDetector');
  final zoom = I<ZoomCubit>();
  final Widget child;

  ZoomDetector({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final MediaQueryData data = MediaQuery.of(context);
    return StreamBuilder(
        stream: I<TextFocus>().stream,
        builder: (context, snapshot) {
          _log.fine('ZoomDetector TextFocus_isActive = ${snapshot.data}');
          final enabled = snapshot.data != true;
          return GestureDetector(
              onScaleStart: enabled ? (details) => zoom.start() : null,
              onScaleUpdate:
                  enabled ? (details) => zoom.update(details.scale) : null,
              onScaleEnd: enabled ? (details) => zoom.end() : null,
              child: BlocBuilder<ZoomCubit, double>(
                  bloc: I<ZoomCubit>(),
                  builder: (BuildContext ctx, zoom) {
                    return MediaQuery(
                      data: data.copyWith(
                        textScaler: TextScaler.linear(zoom),
                      ),
                      child: child,
                    );
                  }));
        });
  }
}
