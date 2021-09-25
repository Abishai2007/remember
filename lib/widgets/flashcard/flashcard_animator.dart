import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/widgets/animation/animation.dart';

import '../widgets.dart';


class FlashcardAnimator extends StatefulWidget {

  FlashcardAnimator({Key? key}):super(key: key);

  @override
  State<StatefulWidget> createState() {
    return FlashcardAnimatorState();
  }
}

class FlashcardAnimatorState extends State<FlashcardAnimator>
    with TickerProviderStateMixin {
  late AnimationController _flipController;
  late AnimationController _slipController;

  @override
  void initState() {
    super.initState();
    _flipController =
        AnimationController(vsync: this, duration: Duration(milliseconds: 600));
    _slipController =
        AnimationController(vsync: this, duration: Duration(milliseconds: 600))
          ..forward();
  }


  @override
  void dispose() {
    _flipController.dispose();
    _slipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FlashcardBloc, FlashcardState>(builder: (ctx, state) {
      final run = state as FlashcardRun;
      if (run is MultiFlashcardRun) {
        return Flipper(
            animationController: _flipController,
            front: SkippedDismisser(
                child: _buildFront(ctx, run, onTap: () => flip())),
            back: ReviewedDismisser(
              child: _buildBack(ctx, run, onTap: () => flip()),
            ),
            onTap: () => flip());
      } else {
        switch (run.box) {
          case Box.NEW:
            return CommittedDismisser(child: _buildBack(ctx, run));
          case Box.DUE:
            return ReviewedDismisser(child: _buildBack(ctx, run));
          default:
            return Flipper(
                animationController: _flipController,
                front: _buildFront(ctx, run, onTap: () => flip()),
                back: _buildBack(ctx, run, onTap: () => flip()));
        }
      }
    });
  }

  Widget _buildFront(BuildContext ctx, FlashcardRun state,
      {void Function()? onTap}) {
    return state.inverse
        ? FlashcardPassage(run: state, onTap: onTap)
        : FlashcardReference(run: state, onTap: onTap);
  }

  Widget _buildBack(BuildContext ctx, FlashcardRun state,
      {void Function()? onTap}) {
    return state.inverse
        ? FlashcardReference(run: state, onTap: onTap)
        : FlashcardPassage(run: state, onTap: onTap);
  }

  void flip() {
    if (_flipController.isAnimating) return;
    // ignore: close_sinks
    final bloc = BlocProvider.of<FlashcardBloc>(context);
    if ((bloc.state as FlashcardRun).reverse) {
      _flipController.reverse().then((_) {
        bloc.add(LineRevealed(lines: 0));
        bloc.add(FlipEnded());
      });
    } else {
      _flipController.forward().then((_) => bloc.add(FlipEnded()));
    }
    bloc.add(FlipStarted());
  }

  void reset() {
    _flipController.reset();
  }
}
