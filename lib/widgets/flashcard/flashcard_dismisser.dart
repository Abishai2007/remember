import 'package:flutter/material.dart';

class CommittedDismisser extends StatelessWidget {
  final Widget child;
  final Function onCommitted;

  const CommittedDismisser({Key key, @required this.child, this.onCommitted}) : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return Dismissible(
      // only backside should be dismissible
      key: UniqueKey(),
      direction: DismissDirection.startToEnd,
      background: Container(
          alignment: Alignment.centerLeft,
          child: Icon(Icons.launch, size: 64.0)),
      onDismissed: (direction) {
        if (direction == DismissDirection.startToEnd) onCommitted();
      },
      child: child,
    );
  }
}

class ReviewedDismisser extends StatelessWidget {
  final Widget child;
  final Function onRemembered;
  final Function onForgotten;

  const ReviewedDismisser({
    Key key,
    @required this.child,
    this.onRemembered,
    this.onForgotten,
  }) : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return Dismissible(
      // only backside should be dismissible
      key: UniqueKey(),
      direction: DismissDirection.horizontal,
      background: _backgroundRemembered(ctx),
      secondaryBackground: _backgroundForgotten(ctx),
      onDismissed: (direction) => direction == DismissDirection.startToEnd
          ? onRemembered()
          : onForgotten(),
      child: child,
    );
  }

  Container _backgroundRemembered(BuildContext ctx) {
    return Container(
        alignment: Alignment.center, child: Icon(Icons.done, size: 64.0));
  }

  Container _backgroundForgotten(BuildContext ctx) {
    return Container(
        alignment: Alignment.center,
        child: Icon(
          Icons.clear,
          size: 64.0,
        ));
  }
}
