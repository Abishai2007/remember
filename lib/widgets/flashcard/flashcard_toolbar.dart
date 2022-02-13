import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/text_service.dart';
import 'package:remem_me/services/verse_service.dart';

import '../widgets.dart';

class ReviewToolbar extends StatelessWidget {
  final GlobalKey<FlashcardAnimatorState> animatorKey;
  final FlashcardRun run;

  const ReviewToolbar({required this.animatorKey, required this.run});

  @override
  Widget build(BuildContext ctx) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[_forgottenButton(ctx)],
      ),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
        Icon(Icons.arrow_back_rounded),
        Icon(Icons.touch_app_rounded),
        Icon(Icons.arrow_forward_rounded),
      ]),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[_rememberedButton(ctx)],
      ),
    ]);
  }

  IconButton _rememberedButton(BuildContext ctx) {
    final revealAll = run.revealLines == 0 ||
        run.revealLines == VerseService().lines(run.verse).length;
    return revealAll
        ? IconButton(
            tooltip: L10n.of(ctx).t8('Flashcard.remembered'),
            icon: Icon(Icons.check_circle_rounded,
                color: Theme.of(ctx).colorScheme.primaryContainer),
            onPressed: () => animatorKey.currentState!.slipRight((_) =>
                BlocProvider.of<FlashcardBloc>(ctx)
                    .add(FlashcardAction(VerseAction.REMEMBERED))),
          )
        : IconButton(
            tooltip: L10n.of(ctx).t8('Flashcard.nextLine'),
            icon: Icon(Icons.help_rounded,
                color: Theme.of(ctx).colorScheme.primaryContainer),
            onPressed: () =>
                BlocProvider.of<FlashcardBloc>(ctx).add(LineRevealed()),
          );
  }

  IconButton _forgottenButton(BuildContext ctx) {
    return IconButton(
      tooltip: L10n.of(ctx).t8('Flashcard.forgotten'),
      icon: Icon(
        Icons.cancel_rounded,
        color: Theme.of(ctx).colorScheme.secondaryContainer,
      ),
      onPressed: () => animatorKey.currentState!.slipLeft((_) =>
          BlocProvider.of<FlashcardBloc>(ctx)
              .add(FlashcardAction(VerseAction.FORGOTTEN))),
    );
  }
}

class CommitToolbar extends StatelessWidget {
  final GlobalKey<FlashcardAnimatorState> animatorKey;

  const CommitToolbar({Key? key, required this.animatorKey}) : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      SizedBox.fromSize(size: Size.fromWidth(36)),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
        SizedBox.fromSize(size: Size.fromWidth(36)),
        Icon(Icons.touch_app_rounded),
        Icon(Icons.arrow_forward_rounded),
      ]),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          IconButton(
            tooltip: L10n.of(ctx).t8('Flashcard.commit'),
            icon: Icon(Icons.launch_rounded,
                color: Theme.of(ctx).colorScheme.primary),
            onPressed: () {
              animatorKey.currentState!.slipRight((_) =>
                  BlocProvider.of<FlashcardBloc>(ctx)
                      .add(FlashcardAction(VerseAction.COMMITTED)));
            },
          )
        ],
      ),
    ]);
  }
}

class FlipToolbar extends StatelessWidget {
  final GlobalKey<FlashcardAnimatorState> animatorKey;

  const FlipToolbar({required this.animatorKey});

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<FlashcardBloc, FlashcardState>(
        builder: (BuildContext ctx, FlashcardState state) =>
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (state is FlashcardRun && !state.inverse)
                      IconButton(
                          tooltip: L10n.of(ctx).t8('Flashcard.hint'),
                          icon: Icon(Icons.help_outline_rounded),
                          onPressed: state.hinting
                              ? null
                              : () => BlocProvider.of<FlashcardBloc>(ctx)
                                  .add(FlashcardHinted()))
                    else
                      SizedBox.fromSize(size: Size.fromWidth(48.0))
                  ]),
              Text(state is MultiFlashcardRun
                  ? '${state.index + 1}/${state.verses.length}'
                  : ''),
              Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    state is MultiFlashcardRun && !state.inverse
                        ? IconButton(
                            tooltip: L10n.of(ctx).t8('Flashcard.lineUp'),
                            icon: Icon(Icons.rule_rounded),
                            onPressed: () {
                              BlocProvider.of<FlashcardBloc>(ctx)
                                  .add(LineRevealed(lines: 1));
                              animatorKey.currentState!.flip();
                            },
                          )
                        : IconButton(
                            tooltip: L10n.of(ctx).t8('Flashcard.flip'),
                            icon: Icon(Icons.flip_rounded),
                            onPressed: () => animatorKey.currentState!.flip(),
                          )
                  ]),
            ]));
  }
}
