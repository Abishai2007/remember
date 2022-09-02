import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_core/app_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/verse_service.dart';

import '../button/button.dart';
import '../widgets.dart';

class ReviewToolbar extends StatelessWidget {
  final GlobalKey<FlashcardAnimatorState> animatorKey;
  final FlashcardRun run;
  final FlashcardBloc bloc;

  const ReviewToolbar(
      {required this.animatorKey, required this.run, required this.bloc});

  @override
  Widget build(BuildContext ctx) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[_forgottenButton(ctx)],
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[_rememberedButton(ctx)],
      ),
    ]);
  }

  Widget _rememberedButton(BuildContext ctx) {
    final revealAll = run.revealLines == 0 ||
        run.revealLines == VerseService().lines(run.verse).length;
    return revealAll
        ? OutlinedIconButton(
            tooltip: L10n.of(ctx).t8('Flashcard.remembered'),
            color: Theme.of(ctx).colorScheme.primaryContainer,
            icon: Icons.check_rounded,
            onPressed: () => animatorKey.currentState!.slipRight(
                (_) => bloc.add(FlashcardAction(VerseAction.REMEMBERED))),
          )
        : OutlinedIconButton(
            tooltip: L10n.of(ctx).t8('Flashcard.nextLine'),
            color: Theme.of(ctx).colorScheme.primaryContainer,
            icon: Icons.spellcheck_rounded,
            onPressed: () => bloc.add(LineRevealed()),
          );
  }

  Widget _forgottenButton(BuildContext ctx) {
    return OutlinedIconButton(
      tooltip: L10n.of(ctx).t8('Flashcard.forgotten'),
      color: Theme.of(ctx).colorScheme.secondaryContainer,
      icon: Icons.clear_rounded,
      onPressed: () => animatorKey.currentState!
          .slipLeft((_) => bloc.add(FlashcardAction(VerseAction.FORGOTTEN))),
    );
  }
}

class CommitToolbar extends StatelessWidget {
  final GlobalKey<FlashcardAnimatorState> animatorKey;
  final FlashcardBloc bloc;

  const CommitToolbar({Key? key, required this.animatorKey, required this.bloc})
      : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      OutlinedIconButton(
          tooltip: L10n.of(ctx).t8('Study.title'),
          icon: Icons.school_rounded,
          onPressed: () => bloc.add(FlashcardStudied())),
      OutlinedIconButton(
          tooltip: L10n.of(ctx).t8('Flashcard.commit'),
          color: Theme.of(ctx).colorScheme.primary,
          icon: Icons.launch_rounded,
          onPressed: () {
            animatorKey.currentState!.slipRight(
                (_) => bloc.add(FlashcardAction(VerseAction.COMMITTED)));
          }),
    ]);
  }
}

class FlipToolbar extends StatelessWidget {
  final GlobalKey<FlashcardAnimatorState> animatorKey;
  final FlashcardBloc bloc;

  const FlipToolbar({required this.animatorKey, required this.bloc});

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<FlashcardBloc, FlashcardState>(
        bloc: bloc,
        builder: (BuildContext ctx, FlashcardState state) =>
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (state is FlashcardRun && !state.inverse && !state.reverse)
                      OutlinedIconButton(
                          tooltip: L10n.of(ctx).t8('Flashcard.hint'),
                          onPressed: state.hinting
                              ? null
                              : () => bloc.add(FlashcardHinted()),
                          icon: Icons.tips_and_updates_rounded)
                    else
                      SizedBox.fromSize(size: Size.fromWidth(48.0))
                  ]),
              Text(state is MultiFlashcardRun
                  ? '${state.index + 1}/${state.verses.length}'
                  : ''),
              Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    state is MultiFlashcardRun &&
                            [Box.DUE, Box.KNOWN].contains(state.box) &&
                            !state.inverse
                        ? OutlinedIconButton(
                            tooltip: L10n.of(ctx).t8('Flashcard.lineUp'),
                            icon: Icons.rule_rounded,
                            color: Theme.of(ctx).primaryColor,
                            onPressed: () {
                              bloc.add(LineRevealed(lines: 1));
                              animatorKey.currentState!.flip();
                            },
                          )
                        : OutlinedIconButton(
                            tooltip: L10n.of(ctx).t8('Flashcard.flip'),
                            icon: Icons.flip_rounded,
                            onPressed: () => animatorKey.currentState!.flip(),
                          )
                  ]),
            ]));
  }
}
