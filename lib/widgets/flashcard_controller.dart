import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_flip_view/flutter_flip_view.dart';
import 'package:remem_me/blocs/blocs.dart';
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
                                        front: FlashcardReference(
                                            verse: state.verse,
                                            onTap: () => _flip(true)),
                                        back: FlashcardDismisser(
                                          onDismissed: () {
                                            print('Dismissed.');
                                          },
                                          child: FlashcardPassage(
                                              verse: state.verse,
                                              onTap: () => _flip(false)),
                                        ))
                                    : FlashcardPassage(
                                        verse: state.verse,
                                      ))),
                        Container(
                          margin: EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 0.0),
                          child: _reverse == null
                              ? EmptyToolbar()
                              : _reverse
                                  ? ReviewToolbar()
                                  : FlipToolbar(),
                        )
                      ],
                    ),
                  ),
                ),
              )
            : Text('Loading...'));
  }
}
