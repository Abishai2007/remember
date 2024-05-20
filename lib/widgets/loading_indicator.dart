import 'package:flutter/material.dart';

class LoadingIndicator extends StatelessWidget {
  LoadingIndicator({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return Container(
        color: Theme.of(ctx).colorScheme.surface.withOpacity(0.5),
        child: Center(
          child: CircularProgressIndicator(),
        ));
  }
}
