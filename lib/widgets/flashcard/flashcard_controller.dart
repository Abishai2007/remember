import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/widgets/loading_indicator.dart';

import 'flashcard.dart';

class FlashcardController extends StatefulWidget {
  final FlashcardBloc bloc;

  const FlashcardController({super.key, required this.bloc});

  @override
  State<StatefulWidget> createState() {
    return _FlashcardControllerState();
  }
}

class _FlashcardControllerState extends State<FlashcardController> {
  static final _log = Logger('_FlashcardControllerState');
  final _animatorKey = GlobalKey<FlashcardAnimatorState>();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FlashcardBloc, FlashcardState>(
      bloc: widget.bloc,
      buildWhen: (previous, current) {
        // Note: This is NOT redundant with FlashcardScreen.buildWhen
        // Both widgets subscribe to the bloc independently via separate BlocBuilder/BlocConsumer:
        // - FlashcardScreen.buildWhen prevents Scaffold/AppBar rebuilds
        // - This buildWhen prevents flashcard content rebuilds (avoids flicker)

        if (previous.runtimeType != current.runtimeType) return true;
        if (previous is! FlashcardRun || current is! FlashcardRun) return true;

        // Don't rebuild for hint-only changes - BlocSelector in FlashcardReference handles that
        return previous.verse.id != current.verse.id ||
               previous.index != current.index ||
               previous.reverse != current.reverse ||
               previous.flipping != current.flipping ||
               previous.visible != current.visible ||
               previous.revealLines != current.revealLines;
        // Note: explicitly NOT checking hinting field
      },
      listener: (ctx, state) {
        if (state is FlashcardEnd) {
          Navigator.pop(ctx);
        }
      },
      builder: (ctx, state) {
        if (state is FlashcardRun) {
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
                                margin: const EdgeInsets.fromLTRB(
                                    17.0, 0.0, 17.0, 0.0),
                                height: 56.0,
                                child: _buildToolbar(state)),
                            Expanded(
                                child: Container(
                                    margin: const EdgeInsets.fromLTRB(
                                        0.0, 4.0, 0.0, 0.0),
                                    constraints:
                                        const BoxConstraints(maxWidth: 800),
                                    child: FlashcardAnimator(
                                        key: _animatorKey, bloc: widget.bloc))),
                          ]))))));
        } else {
          return const LoadingIndicator();
        }
      },
    );
  }

  Widget _buildToolbar(FlashcardRun state) {
    if (!state.reverse || !state.quizzing) {
      return FlipToolbar(
        animatorKey: _animatorKey,
        bloc: widget.bloc,
      );
    } else if (state.box == VerseBox.NEW) {
      return CommitToolbar(animatorKey: _animatorKey, bloc: widget.bloc);
    } else {
      return ReviewToolbar(
          animatorKey: _animatorKey, bloc: widget.bloc, run: state);
    }
  }
}
