import 'package:flutter/material.dart';

class LevelIndicator extends StatelessWidget {
  LevelIndicator({this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Container(
          color: Colors.amber,
          height: 50,
          width: 10,
        ),
        Container(
            color: Colors.black12,
            width: 10,
            child: Center(
                child: Text(level.toString(),
                    style: Theme.of(context).textTheme.caption)))
      ],
    );
  }
}
