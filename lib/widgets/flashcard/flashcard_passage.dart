import 'package:flutter/material.dart';
import 'package:remem_me/blocs/blocs.dart';

import 'flashcard.dart';

class FlashcardPassage extends FlashcardLayout {
  final FlashcardBloc bloc;

  @override
  final gradientBegin = Alignment.topLeft;
  @override
  final gradientEnd = Alignment.bottomRight;

  const FlashcardPassage({
    super.key,
    required this.bloc,
    required run,
    onTap,
  }) : super(run: run, onTap: onTap);


  @override
  Widget content(BuildContext ctx) => PassageScroller(bloc: bloc, run: run);


  @override
  List<Widget> backgroundLayers() {
    final layers = <Widget>[];
    layers.add(levelBackground());
    if (run.verse.image != null) {
      // Use optimized blurred background for passage view (without darkening)
      layers.add(blurredImageBackground());
      // Add dark overlay for better text readability
      layers.add(darkOverlayBackground());
    }
    return layers;
  }

  /// Creates a dark overlay for better text readability over blurred images
  Widget darkOverlayBackground() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0x80000000), // Semi-transparent black overlay
      ),
    );
  }
}



