import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/verse_service.dart';

class ReviewToolbar extends StatelessWidget {
  final FlashcardRun run;

  const ReviewToolbar({Key key, @required this.run}) : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          _forgottenButton(ctx)
        ],
      ),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
        Icon(Icons.arrow_back_rounded),
        Icon(Icons.touch_app_rounded),
        Icon(Icons.arrow_forward_rounded),
      ]),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          _rememberedButton(ctx)
        ],
      ),
    ]);
  }

  IconButton _rememberedButton(BuildContext ctx) {
    print('run.revealing: ' + run.revealing.toString());
    print('run.verse.length: ' + VerseService().lines(run.verse).length.toString());
    final revealingAll = run.revealing == -1 || run.revealing == VerseService().lines(run.verse).length;
    return IconButton(
          icon: Icon(revealingAll ? Icons.check_circle_rounded : Icons.help_rounded, color: Theme.of(ctx).accentColor),
          onPressed: () => BlocProvider.of<FlashcardBloc>(ctx)
              .add(revealingAll
                  ? FlashcardAction(VerseAction.REMEMBERED)
                  : FlashcardRevealed()),
        );
  }

  IconButton _forgottenButton(BuildContext ctx) {
    return IconButton(
          icon: Icon(
            Icons.cancel_rounded,
            color: Theme.of(ctx).primaryColor,
          ),
          onPressed: () => BlocProvider.of<FlashcardBloc>(ctx)
              .add(FlashcardAction(VerseAction.FORGOTTEN)),
        );
  }
}

class CommitToolbar extends StatelessWidget {
  const CommitToolbar({Key key}) : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      SizedBox.fromSize(size: Size(36, 36)),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
        SizedBox.fromSize(size: Size(36, 36)),
        Icon(Icons.touch_app_rounded),
        Icon(Icons.arrow_forward_rounded),
      ]),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          IconButton(
            icon: Icon(Icons.school_rounded, color: Theme.of(ctx).disabledColor),
            onPressed: () => BlocProvider.of<FlashcardBloc>(ctx)
                .add(FlashcardAction(VerseAction.COMMITTED)),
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
                    icon: Icon(state is MultiFlashcardRun && !state.inverse ? Icons.rule_rounded : Icons.flip_rounded),
                    onPressed: onTap,
                  )
                ],
              ),
              Text(state is MultiFlashcardRun
                  ? '${state.index + 1}/${state.verses.length}'
                  : ''),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  IconButton(icon: Icon(Icons.help_outline_rounded), onPressed: () {}),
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
