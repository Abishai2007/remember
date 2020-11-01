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

  void _flip(BuildContext ctx, MultiFlashcardRun run) {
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
        if(!state.visible) {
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
                          child: state is MultiFlashcardRun
                              ? FlipView(
                                  animationController: _curvedAnimation,
                                  front: _buildFront(ctx, state,
                                      onTap: () => _flip(ctx, state)),
                                  back: ReviewedDismisser(
                                    onRemembered: () =>
                                        _onRemembered(ctx, state),
                                    onForgotten: () => _onForgotten(ctx, state),
                                    child: _buildBack(ctx, state,
                                        onTap: () => _flip(ctx, state)),
                                  ))
                              : _buildBack(ctx, state))),
                  Container(
                      margin: EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 0.0),
                      child: _buildToolbar(ctx, state))
                ],
              ),
            ),
          ),
        );
      }
      if (state is FlashcardFinished) WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pop(ctx);
      });;
      return Text('Loading...');
    });
  }

  Widget _buildFront(BuildContext ctx, MultiFlashcardRun state,
      {Function onTap}) {
    switch (state.box) {
      case Box.NEW:
        return FlashcardReference(verse: state.verse, onTap: onTap);
      case Box.DUE:
        return FlashcardReference(verse: state.verse, onTap: onTap);
      case Box.KNOWN:
        return FlashcardPassage(verse: state.verse, onTap: onTap);
      default:
        return FlashcardReference(verse: state.verse, onTap: onTap);
    }
  }

  Widget _buildBack(BuildContext ctx, FlashcardRun state, {Function onTap}) {
    switch (state.box) {
      case Box.NEW:
        return FlashcardPassage(verse: state.verse, onTap: onTap);
      case Box.DUE:
        return FlashcardPassage(verse: state.verse, onTap: onTap);
      case Box.KNOWN:
        return FlashcardReference(verse: state.verse, onTap: onTap);
      default:
        return FlashcardPassage(verse: state.verse, onTap: onTap);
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
        return CommitToolbar(onCommitted: () => _onCommitted(ctx, state));
      case Box.DUE:
        return ReviewToolbar(
            onRemembered: () => _onRemembered(ctx, state),
            onForgotten: () => _onForgotten(ctx, state));
      case Box.KNOWN:
        return ReviewToolbar(
            onRemembered: () => _onRemembered(ctx, state),
            onForgotten: () => _onForgotten(ctx, state));
      default:
        return EmptyToolbar();
    }
  }

  void _onCommitted(BuildContext ctx, FlashcardState state) {
    BlocProvider.of<FlashcardBloc>(ctx)
        .add(FlashcardAction(VerseAction.COMMITTED));
  }

  void _onRemembered(BuildContext ctx, FlashcardState state) {
    BlocProvider.of<FlashcardBloc>(ctx)
        .add(FlashcardAction(VerseAction.REMEMBERED));
  }

  void _onForgotten(BuildContext ctx, FlashcardState state) {
    BlocProvider.of<FlashcardBloc>(ctx)
        .add(FlashcardAction(VerseAction.FORGOTTEN));
  }
}
