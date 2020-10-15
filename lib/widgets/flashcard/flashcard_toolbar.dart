import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';

class ReviewToolbar extends StatelessWidget {
  final Function onRemembered;
  final Function onForgotten;

  const ReviewToolbar({Key key, this.onRemembered, this.onForgotten})
      : super(key: key);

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
            onPressed: () => BlocProvider.of<FlashcardBloc>(ctx)
                .add(FlashcardAction(VerseAction.FORGOTTEN)),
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
            onPressed: onRemembered,
          )
        ],
      ),
    ]);
  }
}

class CommitToolbar extends StatelessWidget {
  final Function onCommitted;

  const CommitToolbar({Key key, this.onCommitted}) : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          IconButton(
            icon: Icon(Icons.launch, color: Theme.of(ctx).accentColor),
            onPressed: onCommitted,
          )
        ],
      ),
    ]);
  }
}

class FlipToolbar extends StatelessWidget {
  final Function onTap;

  const FlipToolbar({Key key, @required this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<FlashcardBloc, FlashcardState>(
        builder: (BuildContext ctx, FlashcardState state) =>
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  IconButton(
                    icon: Icon(Icons.flip),
                    onPressed: onTap,
                  )
                ],
              ),
              // Text('${position + 1}/$length'),
              Text(state is MultiFlashcardRun
                  ? '${state.index + 1}/${state.verses.length}'
                  : ''),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  IconButton(icon: Icon(Icons.help_outline), onPressed: () {}),
                ],
              ),
            ]));
  }
}

class EmptyToolbar extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return SizedBox(
      height: 48,
    );
  }
}
