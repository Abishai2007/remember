import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/blocs/blocs.dart';

import '../../theme.dart';
import 'efficient_blur_container.dart';
import 'optimized_background_image.dart';

abstract class FlashcardLayout extends StatelessWidget {
  const FlashcardLayout({
    super.key,
    required this.run,
    this.onTap,
    this.onLongPress,
  });

  final FlashcardRun run;
  final Function? onTap;
  final void Function()? onLongPress;

  Alignment get gradientBegin;

  Alignment get gradientEnd;

  Widget content(BuildContext ctx);

  @override
  Widget build(BuildContext ctx) {
    final layers = backgroundLayers();
    layers.add(Material(
      color: Colors.transparent,
      child: InkWell(
        splashColor: Colors.white.withValues(alpha: 0.1),
        highlightColor: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        onTap: onTap as void Function()?,
        onLongPress: onLongPress,
        child: Theme(
            data: AppTheme.dark.copyWith(canvasColor: Colors.transparent),
            child: content(ctx)),
      ),
    ));
    return Card(
      elevation: 4,
      clipBehavior: Clip.hardEdge,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Stack(children: layers),
    );
  }

  List<Widget> backgroundLayers();

  Widget levelBackground() {
    // todo: get default color from account setting
    return Stack(children: [
      Container(
          color: run.verse.color ?? AppColor.base,
          margin: const EdgeInsets.all(1.0)),
      BackgroundUtil.lightGradientLayer(begin: gradientBegin, end: gradientEnd)
    ]);
  }

  Widget blurredImageBackground() {
    // Use efficient GPU-accelerated blur
    return OptimizedBackgroundImage(
      key: ValueKey('blurred_${run.verse.image}'),
      imageUrl: run.verse.image!,
      isBlurred: true,
      blurSigma: 10.0, // Adjusted for better visual match with previous implementation
      fit: BoxFit.cover,
      placeholderColor: run.verse.color ?? AppColor.base,
    );
  }

  Widget imageBackground() {
    // Use optimized background for non-blurred images
    // Use same container structure as blurred to ensure consistent dimensions
    return OptimizedBackgroundImage(
      key: ValueKey('regular_${run.verse.image}'),
      imageUrl: run.verse.image!,
      isBlurred: false,
      fit: BoxFit.cover,
      placeholderColor: run.verse.color ?? AppColor.base,
    );
  }

  Widget defaultBackground() {
    return levelBackground();
  }

  List<Shadow> textShadows() {
    return run.verse.image != null
        ? [
            Shadow(
              blurRadius: 12.0,
              color: Colors.grey[800]!.withValues(alpha: 0.9),
              offset: Offset(0.0, 2.0),
            ),
            Shadow(
              blurRadius: 8.0,
              color: Colors.grey[800]!.withValues(alpha: 0.8),
              offset: Offset(1.0, 1.0),
            ),
            Shadow(
              blurRadius: 6.0,
              color: Colors.grey[800]!.withValues(alpha: 0.8),
              offset: Offset(-1.0, 0.0),
            ),
          ]
        : [];
  }

  /// Preload background images for better navigation performance
  static Future<void> preloadBackgroundImages(
    List<FlashcardRun> runs, [
    BuildContext? context,
  ]) async {
    final imageUrls = runs
        .where((run) => run.verse.image != null)
        .map((run) => run.verse.image!)
        .toSet()
        .toList();

    if (imageUrls.isNotEmpty && context != null) {
      // Use the efficient blur preloader only if context is available
      await EfficientBlurPreloader.preloadBlurredImages(context, imageUrls);
    }
  }

}
