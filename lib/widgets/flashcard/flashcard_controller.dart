import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/widgets/loading_indicator.dart';

import 'flashcard.dart';





class FlashcardController extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _FlashcardControllerState();
  }
}


class _FlashcardControllerState extends State<FlashcardController> {
  final _animatorKey = GlobalKey<FlashcardAnimatorState>();


  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FlashcardBloc, FlashcardState>(
      listener: (ctx, state) {
        if (state is FlashcardEnd) {
          Navigator.pop(ctx);
        }
      },
      builder: (ctx, state) {
        if (state is FlashcardRun) {
          if (!state.visible) {
            _animatorKey.currentState!.reset();
            BlocProvider.of<FlashcardBloc>(ctx).add(FlipReset());
            return SizedBox.shrink();
          }
          return ClipRect(
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: Center(
                child: Column(
                  children: <Widget>[
                    Expanded(
                        child: Container(
                            margin: EdgeInsets.fromLTRB(0.0, 4.0, 0.0, 0.0),
                            child: FlashcardAnimator(key: _animatorKey))),
                    Container(
                        margin: EdgeInsets.fromLTRB(4.0, 0.0, 4.0, 0.0),
                        height: 40.0,
                        child: _buildToolbar(ctx, state))
                  ],
                ),
              ),
            ),
          );
        } else {
          return LoadingIndicator();
        }
      },
    );
  }



  Widget _buildToolbar(
    BuildContext ctx,
    FlashcardRun state) {
    if (state.flipping) return SizedBox.shrink();
    if (state is MultiFlashcardRun && !state.reverse)
      return FlipToolbar(
        onTap: () {
          if (!state.inverse) {
            BlocProvider.of<FlashcardBloc>(ctx).add(LineRevealed(lines: 1));
          }
          _animatorKey.currentState!.flip();
        },
      );
    switch (state.box) {
      case Box.NEW:
        return CommitToolbar();
      case Box.DUE:
        return ReviewToolbar(run: state);
      case Box.KNOWN:
        return state is MultiFlashcardRun
            ? ReviewToolbar(run: state)
            : FlipToolbar(onTap: () => _animatorKey.currentState!.flip());
      default:
        return FlipToolbar(onTap: () => _animatorKey.currentState!.flip());
    }
  }
}
