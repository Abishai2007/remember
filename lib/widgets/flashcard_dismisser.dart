import 'package:flutter/material.dart';

class FlashcardDismisser extends StatelessWidget {
  final Widget child;
  final Function onDismissed;
  final Function onDismissedSecondary;

  const FlashcardDismisser(
      {Key key,
      @required this.child,
      @required this.onDismissed,
      this.onDismissedSecondary})
      : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return Dismissible(
      // only backside should be dismissible
      key: UniqueKey(),
      direction: DismissDirection.startToEnd,
      background: Container(
          alignment: Alignment.centerLeft,
          child: Icon(Icons.launch, size: 64.0)),
      onDismissed: (direction) => direction == DismissDirection.startToEnd
          ? onDismissed()
          : onDismissedSecondary(),
      child: child,
    );
  }

}
