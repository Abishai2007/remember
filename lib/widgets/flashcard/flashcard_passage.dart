import 'package:flutter/material.dart';

import 'flashcard.dart';

class FlashcardPassage extends FlashcardLayout {
  @override
  final gradientBegin = Alignment.topRight;
  @override
  final gradientEnd = Alignment.bottomLeft;

  const FlashcardPassage({
    super.key,
    required run,
    onTap,
  }) : super(run: run, onTap: onTap);


  @override
  Widget content(BuildContext ctx) => PassageScroller(run: run);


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



