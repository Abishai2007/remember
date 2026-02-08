import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';

import '../../models/flashcard/flashcard_state_selector.dart';
import 'flashcard.dart';

class FlashcardController extends StatefulWidget {
  final FlashcardBloc bloc;
  final FlashcardRun state;
  final bool noteEnabled;

  const FlashcardController({
    super.key,
    required this.bloc,
    required this.state,
    this.noteEnabled = false,
  });

  @override
  State<StatefulWidget> createState() {
    return _FlashcardControllerState();
  }
}

class _FlashcardControllerState extends State<FlashcardController> {
  final _animatorKey = GlobalKey<FlashcardAnimatorState>();

  @override
  Widget build(BuildContext context) {
    final state = widget.state;

    if (!state.visible) {
      _animatorKey.currentState?.reset();
      widget.bloc.add(FlipReset());
      return const SizedBox.shrink();
    }

    return BlocProvider<VoiceBloc>(
      create: (_) => VoiceBloc(widget.bloc),
      child: ClipRect(
        child: Padding(
          padding: const EdgeInsets.all(4.0),
          child: Center(
            child: SafeArea(
              child: Column(
                verticalDirection: VerticalDirection.up,
                children: <Widget>[
                  Container(
                    margin: const EdgeInsets.fromLTRB(17.0, 0.0, 17.0, 0.0),
                    height: 56.0,
                    child: _FlashcardToolbar(
                      animatorKey: _animatorKey,
                      bloc: widget.bloc,
                      noteEnabled: widget.noteEnabled,
                    ),
                  ),
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(0.0, 4.0, 0.0, 0.0),
                      constraints: const BoxConstraints(maxWidth: 800),
                      child: FlashcardAnimator(
                        key: _animatorKey,
                        bloc: widget.bloc,
                        state: state,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Toolbar data - includes ALL fields that affect toolbar rendering.
///
/// Includes reverse, flipping, box, quizzing which determine which toolbar to show.
/// MUST include: reverse, flipping (enable/disable buttons)
/// MUST include: box, quizzing (determine which toolbar to show)
/// MUST include: revealLines (affects ReviewToolbar button state)
/// MUST include: verse.id (affects ReviewToolbar isAllRevealed calculation)
class _ToolbarData extends FlashcardStateSelector<_ToolbarData> {
  _ToolbarData(super.state);

  @override
  List<Object?> get comparisonFields {
    final run = state as FlashcardRun;
    return [
      run.verse.id,
      run.verse.note,
      run.index,
      run.reverse,
      run.flipping,
      run.box,
      run.quizzing,
      run.inverse,
      run.revealLines,
      run.verses.length,
    ];
  }
}

/// Toolbar builder with independent BlocSelector subscription
/// This widget is never recreated, so BlocSelector subscription persists
class _FlashcardToolbar extends StatelessWidget {
  final GlobalKey<FlashcardAnimatorState> animatorKey;
  final FlashcardBloc bloc;
  final bool noteEnabled;

  const _FlashcardToolbar({
    required this.animatorKey,
    required this.bloc,
    required this.noteEnabled,
  });

  @override
  Widget build(BuildContext context) {
    return BlocSelector<FlashcardBloc, FlashcardState, _ToolbarData>(
      bloc: bloc,
      selector: (state) => _ToolbarData(state),
      builder: (ctx, data) {
        final state = data.state;
        if (state is! FlashcardRun) {
          return const SizedBox.shrink();
        }

        if (!state.reverse || !state.quizzing) {
          return FlipToolbar(
            animatorKey: animatorKey,
            bloc: bloc,
            noteEnabled: noteEnabled,
          );
        } else if (state.box == VerseBox.NEW) {
          return CommitToolbar(
            animatorKey: animatorKey,
            bloc: bloc,
            noteEnabled: noteEnabled,
          );
        } else {
          return ReviewToolbar(
            animatorKey: animatorKey,
            bloc: bloc,
            run: state,
            noteEnabled: noteEnabled,
          );
        }
      },
    );
  }
}
