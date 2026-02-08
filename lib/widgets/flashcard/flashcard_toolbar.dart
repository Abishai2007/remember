import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/verse_service.dart';

import '../../dialogs/dialogs.dart';
import '../widgets.dart';

class ReviewToolbar extends StatelessWidget {
  final GlobalKey<FlashcardAnimatorState> animatorKey;
  final FlashcardRun run;
  final FlashcardBloc bloc;
  final bool noteEnabled;
  final bool isAllRevealed;

  ReviewToolbar(
      {super.key,
      required this.animatorKey,
      required this.run,
      required this.bloc,
      this.noteEnabled = false})
      : isAllRevealed = _isAllRevealed(run);

  static bool _isAllRevealed(FlashcardRun run) {
    return run.revealLines == 0 ||
        run.revealLines == VerseService().lines(run.verse).length;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent) {
          if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
            _slipRight();
            return KeyEventResult.handled;
          } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
            _slipLeft();
            return KeyEventResult.handled;
          } else if (event.logicalKey == LogicalKeyboardKey.period &&
              !isAllRevealed) {
            bloc.add(const LineRevealed());
            return KeyEventResult.handled;
          } else if ([LogicalKeyboardKey.enter, LogicalKeyboardKey.numpadEnter]
              .contains(event.logicalKey)) {
            animatorKey.currentState!.flip();
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      },
      child: _ToolbarRow(
        left: _forgottenButton(context),
        right: _rememberedButton(context),
        run: run,
        noteEnabled: noteEnabled,
      ),
    );
  }

  Widget _rememberedButton(BuildContext ctx) {
    return isAllRevealed
        ? OutlinedIconButton(
            tooltip:
                '${L10n.of(ctx).t8('Flashcard.remembered')} ${kIsWeb ? '➡️' : '⇨'}',
            color: Theme.of(ctx).colorScheme.secondary,
            icon: Icons.check_rounded,
            onPressed: run.flipping ? null : () => _slipRight(),
          )
        : OutlinedIconButton(
            tooltip:
                '${L10n.of(ctx).t8('Flashcard.nextLine')} ${kIsWeb ? '⏺️' : '•'}',
            color: Theme.of(ctx).colorScheme.secondary,
            icon: Icons.spellcheck_rounded,
            onPressed:
                run.flipping ? null : () => bloc.add(const LineRevealed()),
          );
  }

  Widget _forgottenButton(BuildContext ctx) {
    return OutlinedIconButton(
      tooltip:
          '${L10n.of(ctx).t8('Flashcard.forgotten')} ${kIsWeb ? '⬅️' : '⇦'}',
      color: Theme.of(ctx).colorScheme.tertiary,
      icon: Icons.clear_rounded,
      onPressed: run.flipping ? null : () => _slipLeft(),
    );
  }

  void _slipRight() {
    return animatorKey.currentState!.slipRight(
        (_) => bloc.add(const FlashcardAction(VerseAction.REMEMBERED)));
  }

  void _slipLeft() {
    return animatorKey.currentState!.slipLeft(
        (_) => bloc.add(const FlashcardAction(VerseAction.FORGOTTEN)));
  }
}

class CommitToolbar extends StatelessWidget {
  final GlobalKey<FlashcardAnimatorState> animatorKey;
  final FlashcardBloc bloc;
  final bool noteEnabled;

  const CommitToolbar(
      {super.key,
      required this.animatorKey,
      required this.bloc,
      this.noteEnabled = false});

  @override
  Widget build(BuildContext ctx) {
    final run = bloc.state as FlashcardRun;
    return _ToolbarRow(
      left: OutlinedIconButton(
          tooltip: L10n.of(ctx).t8('Study.title'),
          icon: Icons.school_rounded,
          onPressed: run.flipping ? null : () => bloc.add(FlashcardStudied())),
      right: OutlinedIconButton(
          tooltip: L10n.of(ctx).t8('Flashcard.commit'),
          color: Theme.of(ctx).colorScheme.primary,
          icon: Icons.launch_rounded,
          onPressed: run.flipping
              ? null
              : () {
                  animatorKey.currentState!.slipRight((_) =>
                      bloc.add(const FlashcardAction(VerseAction.COMMITTED)));
                }),
      run: run,
      noteEnabled: noteEnabled,
    );
  }
}

class FlipToolbar extends StatelessWidget {
  final GlobalKey<FlashcardAnimatorState> animatorKey;
  final FlashcardBloc bloc;
  final bool noteEnabled;

  const FlipToolbar(
      {super.key,
      required this.animatorKey,
      required this.bloc,
      this.noteEnabled = false});

  @override
  Widget build(BuildContext ctx) {
    final run = bloc.state as FlashcardRun;
    final hintsEnabled = !run.inverse && !run.reverse;
    final linesEnabled = [VerseBox.DUE, null].contains(run.box) && !run.inverse;
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        return _onKeyEvent(event, linesEnabled, hintsEnabled);
      },
      child: _ToolbarRow(
        left: OutlinedIconButton(
            tooltip: L10n.of(ctx).t8('Study.title'),
            icon: Icons.school_rounded,
            onPressed:
                run.flipping ? null : () => bloc.add(FlashcardStudied())),
        right: linesEnabled
            ? OutlinedIconButton(
                tooltip:
                    '${L10n.of(ctx).t8('Flashcard.lineUp')} ${kIsWeb ? '⏺️' : '•'}',
                icon: Icons.rule_rounded,
                color: Theme.of(ctx).colorScheme.primary,
                onPressed: run.flipping ? null : () => _revealLines(),
              )
            : OutlinedIconButton(
                tooltip:
                    '${L10n.of(ctx).t8('Flashcard.flip')} ${kIsWeb ? '↩️' : '↩'}',
                icon: Icons.flip_rounded,
                color: run.quizzing
                    ? Theme.of(ctx).colorScheme.primary
                    : Theme.of(ctx).colorScheme.onSurfaceVariant,
                onPressed: run.flipping ? null : () => _flip(),
              ),
        run: run,
        noteEnabled: noteEnabled,
      ),
    );
  }

  KeyEventResult _onKeyEvent(
      KeyEvent event, bool linesEnabled, bool hintsEnabled) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.period && linesEnabled) {
        _revealLines();
        return KeyEventResult.handled;
      } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
        _slipUp();
        return KeyEventResult.handled;
      } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
        _slipDown();
        return KeyEventResult.handled;
      } else if (event.logicalKey == LogicalKeyboardKey.space && hintsEnabled) {
        _showHint();
        return KeyEventResult.handled;
      } else if ([LogicalKeyboardKey.enter, LogicalKeyboardKey.numpadEnter]
          .contains(event.logicalKey)) {
        _flip();
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  void _revealLines() {
    bloc.add(const LineRevealed(lines: 1));
    _flip();
  }

  void _flip() {
    animatorKey.currentState!.flip();
  }

  void _showHint() {
    bloc.add(FlashcardHinted());
  }

  void _slipUp() {
    return animatorKey.currentState!
        .slipUp((_) => bloc.add(const FlashcardAction(VerseAction.RETRACTED)));
  }

  void _slipDown() {
    return animatorKey.currentState!
        .slipDown((_) => bloc.add(const FlashcardAction(VerseAction.SKIPPED)));
  }
}

class CardCounter extends StatelessWidget {
  final FlashcardState state;

  const CardCounter(this.state, {super.key});

  @override
  Widget build(BuildContext context) {
    final state = this.state;
    final plainStyle = TextStyle(color: Theme.of(context).colorScheme.outline);
    final boldStyle = plainStyle.copyWith(fontWeight: FontWeight.w700);
    if (state is! FlashcardRun) return const SizedBox.shrink();
    return Row(
      children: [
        Text(
          '${state.verses.length}',
          style: state.discrete ? plainStyle : boldStyle,
        ),
        Text(
          ' | ${state.index + 1}',
          style: state.discrete ? boldStyle : plainStyle,
        ),
      ],
    );
  }
}

class _ToolbarRow extends StatelessWidget {
  final Widget left;
  final Widget right;
  final FlashcardRun run;
  final bool noteEnabled;

  const _ToolbarRow({
    required this.left,
    required this.right,
    required this.run,
    required this.noteEnabled,
  });

  @override
  Widget build(BuildContext context) {
    final hasNote = noteEnabled &&
        run.verse.note != null &&
        run.verse.note!.isNotEmpty;

    return Row(
      children: [
        Expanded(child: Align(alignment: AlignmentDirectional.centerStart, child: left)),
        CardCounter(run),
        Expanded(
          child: Row(
            children: [
              if (hasNote) ...[
                const Spacer(),
                Tooltip(
                  message: L10n.of(context).t8('Verse.note'),
                  child: GestureDetector(
                    onTap: () => _openNote(context),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Icon(
                        Icons.sticky_note_2_outlined,
                        //color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.7),
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
              const Spacer(),
              right,
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _openNote(BuildContext context) async {
    final flashcardBloc = BlocProvider.of<FlashcardBloc>(context);
    final verse = run.verse;
    final updatedVerse = await showModalBottomSheet<Verse>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => NoteBottomSheet(
        verse: verse,
        onSaved: (v) => flashcardBloc.add(FlashcardVerseUpdated(v)),
      ),
    );
    if (updatedVerse != null) {
      I<UndoBloc>().add(UndoAdded([Undo(EntityAction.update, [verse])]));
    }
  }
}
