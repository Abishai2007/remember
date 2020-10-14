import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_flip_view/flutter_flip_view.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/widgets/flashcard_dismisser.dart';

import 'widgets.dart';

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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FlashcardBloc, FlashcardState>(
        builder: (BuildContext ctx, FlashcardState state) => state
                is FlashcardRun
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
                                        front: _buildFront(ctx, state, onTap: () => _flip(true)),
                                        back: ReviewedDismisser(
                                          child: _buildBack(ctx, state, onTap: () => _flip(true)),
                                        ))
                                    :  _buildBack(ctx, state))),
                        Container(
                          margin: EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 0.0),
                          child: _buildToolbar(ctx, state)
                        )
                      ],
                    ),
                  ),
                ),
              )
            : Text('Loading...'));
  }

  Widget _buildFront(BuildContext ctx, MultiFlashcardRun state, {Function onTap}) {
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

  Widget _buildToolbar(BuildContext ctx, FlashcardRun state, {Function onTap}) {
    if(_reverse == null) return EmptyToolbar();
    if(state is MultiFlashcardRun && !_reverse) return FlipToolbar();
    switch (state.box) {
      case Box.NEW:
        return CommitToolbar();
      case Box.DUE:
        return ReviewToolbar();
      case Box.KNOWN:
        return ReviewToolbar();
      default:
        return EmptyToolbar();
    }
  }
}
