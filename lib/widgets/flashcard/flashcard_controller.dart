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
  bool _reverse = false;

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

  void _flip(bool reverse) {
    if (_animationController.isAnimating) return;
    if (reverse) {
      setState(() => _reverse = null);
      _animationController
          .forward()
          .then((value) => setState(() => _reverse = true));
    } else {
      setState(() => _reverse = null);
      _animationController
          .reverse()
          .then((value) => setState(() => _reverse = false));
    }
  }

  void _restart() {
    _reverse = false;
    _animationController.reset();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FlashcardBloc, FlashcardState>(
        builder: (BuildContext ctx, FlashcardState state) {
          return state is FlashcardRun
              ? ClipRect(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Center(
                child: Column(
                  children: <Widget>[
                    Expanded(
                        child: Container(
                            margin:
                            EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 0.0),
                            child: state is MultiFlashcardRun
                                ? FlipView(
                                animationController: _curvedAnimation,
                                front: _buildFront(ctx, state,
                                    onTap: () => _flip(true)),
                                back: ReviewedDismisser(
                                  onRemembered: () => _onRemembered(ctx),
                                  onForgotten: () => _onForgotten(ctx),
                                  child: _buildBack(ctx, state,
                                      onTap: () => _flip(false)),
                                ))
                                : _buildBack(ctx, state))),
                    Container(
                        margin: EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 0.0),
                        child: _buildToolbar(ctx, state))
                  ],
                ),
              ),
            ),
          )
              : Text('Loading...');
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

  Widget _buildToolbar(BuildContext ctx, FlashcardRun state,) {
    if (_reverse == null) return EmptyToolbar();
    if (state is MultiFlashcardRun && !_reverse)
      return FlipToolbar(
        onTap: () => _flip(true),
      );
    switch (state.box) {
      case Box.NEW:
        return CommitToolbar(
            onCommitted: () => _onCommitted(ctx));
      case Box.DUE:
        return ReviewToolbar(
            onRemembered: () => _onRemembered(ctx),
            onForgotten: () => _onForgotten(ctx));
      case Box.KNOWN:
        return ReviewToolbar(
            onRemembered: () => _onRemembered(ctx),
            onForgotten: () => _onForgotten(ctx));
      default:
        return EmptyToolbar();
    }
  }

  Function _onCommitted(BuildContext ctx) {
    BlocProvider.of<FlashcardBloc>(ctx)
        .add(FlashcardAction(VerseAction.COMMITTED));
    setState(_restart);
  }

  Function _onRemembered(BuildContext ctx) {
    BlocProvider.of<FlashcardBloc>(ctx)
        .add(FlashcardAction(VerseAction.REMEMBERED));
    setState(_restart);
  }

  Function _onForgotten(BuildContext ctx) {
    BlocProvider.of<FlashcardBloc>(ctx)
        .add(FlashcardAction(VerseAction.FORGOTTEN));
    setState(_restart);
  }
}
