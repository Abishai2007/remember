import 'package:flutter/material.dart';

class ReviewToolbar extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          IconButton(
            icon: Icon(
              Icons.cancel,
              color: Theme.of(ctx).primaryColor,
            ),
            onPressed: () {},
          )
        ],
      ),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
        Icon(Icons.arrow_back),
        Icon(Icons.touch_app),
        Icon(Icons.arrow_forward),
      ]),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          IconButton(
              icon: Icon(Icons.check_circle, color: Theme.of(ctx).accentColor),
              onPressed: () {}),
        ],
      ),
    ]);
  }
}

class CommitToolbar extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          IconButton(
              icon: Icon(Icons.launch, color: Theme.of(ctx).accentColor),
              onPressed: () {}),
        ],
      ),
    ]);
  }
}


class FlipToolbar extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          IconButton(
            icon: Icon(Icons.flip),
            onPressed: () {},
          )
        ],
      ),
      // Text('${position + 1}/$length'),
      Text('3/4'),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          IconButton(icon: Icon(Icons.help_outline), onPressed: () {}),
        ],
      ),
    ]);
  }
}


class EmptyToolbar extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return SizedBox(height: 48,);
  }
}