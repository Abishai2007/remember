import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_flip_view/flutter_flip_view.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'flashcard.dart';

class FlashcardController extends StatefulWidget {
  @override
  _FlashcardControllerState createState() => _FlashcardControllerState();
}

class _FlashcardControllerState extends State<FlashcardController>
    with SingleTickerProviderStateMixin {
  AnimationController _animationController;
  Animation<double> _curvedAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
        vsync: this, duration: Duration(milliseconds: 1000));
    _curvedAnimation =
        CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _flip(BuildContext ctx, FlashcardRun run) {
    if (_animationController.isAnimating) return;
    // ignore: close_sinks
    final bloc = BlocProvider.of<FlashcardBloc>(ctx);
    bloc.add(FlashcardFlippedInProgress());
    TickerFuture ticker = run.reverse
        ? _animationController.reverse()
        : _animationController.forward();
    ticker.then((value) => bloc.add(FlashcardFlippedSuccess()));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FlashcardBloc, FlashcardState>(
        builder: (BuildContext ctx, FlashcardState state) {
      if (state is FlashcardRun) {
        if (!state.visible) {
          _animationController.reset();
          BlocProvider.of<FlashcardBloc>(ctx).add(FlashcardResetSuccess());
          return SizedBox.shrink();
        }
        return ClipRect(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Column(
                children: <Widget>[
                  Expanded(
                      child: Container(
                          margin: EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 0.0),
                          child: _buildCard(ctx, state))),
                  Container(
                      margin: EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 0.0),
                      child: _buildToolbar(ctx, state))
                ],
              ),
            ),
          ),
        );
      }
      if (state is FlashcardFinished)
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.pop(ctx);
        });
      ;
      return Text('Loading...');
    });
  }

  Widget _buildCard(BuildContext ctx, FlashcardRun state) {
    if (state is MultiFlashcardRun) {
      return FlipView(
          animationController: _curvedAnimation,
          front: _buildFront(ctx, state, onTap: () => _flip(ctx, state)),
          back: ReviewedDismisser(
            child: _buildBack(ctx, state, onTap: () => _flip(ctx, state)),
          ));
    } else {
      switch (state.box) {
        case Box.NEW:
          return CommittedDismisser(child: _buildBack(ctx, state));
        case Box.DUE:
          return ReviewedDismisser(child: _buildBack(ctx, state));
        default:
          return FlipView(
            animationController: _curvedAnimation,
            front: _buildFront(ctx, state, onTap: () => _flip(ctx, state)),
            back: _buildBack(ctx, state, onTap: () => _flip(ctx, state)),
          );
      }
    }
  }

  Widget _buildFront(BuildContext ctx, FlashcardRun state, {Function onTap}) {
    switch (state.box) {
      case Box.NEW:
        return FlashcardReference(verse: state.verse, onTap: onTap);
      case Box.DUE:
        return FlashcardReference(verse: state.verse, onTap: onTap);
      default:
        return FlashcardPassage(verse: state.verse, onTap: onTap);
    }
  }

  Widget _buildBack(BuildContext ctx, FlashcardRun state, {Function onTap}) {
    switch (state.box) {
      case Box.NEW:
        return FlashcardPassage(verse: state.verse, onTap: onTap);
      case Box.DUE:
        return FlashcardPassage(verse: state.verse, onTap: onTap);
      default:
        return FlashcardReference(verse: state.verse, onTap: onTap);
    }
  }

  Widget _buildToolbar(
    BuildContext ctx,
    FlashcardRun state,
  ) {
    if (state.flipping) return EmptyToolbar();
    if (state is MultiFlashcardRun && !state.reverse)
      return FlipToolbar(
        onTap: () => _flip(ctx, state),
      );
    switch (state.box) {
      case Box.NEW:
        return CommitToolbar();
      case Box.DUE:
        return ReviewToolbar();
      case Box.KNOWN:
        return state is MultiFlashcardRun ? ReviewToolbar() : FlipToolbar(onTap: () => _flip(ctx, state));
      default:
        return FlipToolbar(onTap: () => _flip(ctx, state));
    }
  }

}
