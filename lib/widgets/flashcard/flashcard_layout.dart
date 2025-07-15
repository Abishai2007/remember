import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/blocs/blocs.dart';

import '../../theme.dart';
import 'optimized_background_image.dart';
import 'cached_blurred_image_provider.dart';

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
    // Use optimized pre-blurred background with caching
    return OptimizedBackgroundImage(
      key: ValueKey('blurred_${run.verse.image}'),
      imageUrl: run.verse.image!,
      isBlurred: true,
      blurSigma: 2.5,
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
  static Future<void> preloadBackgroundImages(List<FlashcardRun> runs) async {
    final imageUrls = runs
        .where((run) => run.verse.image != null)
        .map((run) => run.verse.image!)
        .toSet()
        .toList();

    if (imageUrls.isNotEmpty) {
      // Preload images by triggering the image providers
      // This will cache both regular and blurred versions automatically
      const batchSize = 3; // Process in small batches to avoid memory spikes

      for (int i = 0; i < imageUrls.length; i += batchSize) {
        final batch = imageUrls.skip(i).take(batchSize);
        final futures = batch.expand((url) => [
          // Preload regular image
          _preloadImage(CachedNetworkImageProvider(url)),
          // Preload blurred image
          _preloadImage(
            CachedBlurredImageProvider(
              imageUrl: url,
              blurSigma: 2.5,
              maxCacheWidth: 800,
              maxCacheHeight: 800,
            ),
          ),
        ]);

        await Future.wait(futures, eagerError: false);

        // Small delay between batches to prevent overwhelming the system
        if (i + batchSize < imageUrls.length) {
          await Future.delayed(const Duration(milliseconds: 100));
        }
      }
    }
  }

  /// Preload an image by resolving its ImageProvider
  static Future<void> _preloadImage(ImageProvider imageProvider) async {
    try {
      final imageStream = imageProvider.resolve(const ImageConfiguration());
      final completer = Completer<void>();
      late ImageStreamListener listener;

      listener = ImageStreamListener((ImageInfo info, bool synchronousCall) {
        imageStream.removeListener(listener);
        completer.complete();
      }, onError: (exception, stackTrace) {
        imageStream.removeListener(listener);
        completer.complete(); // Complete even on error to avoid hanging
      });

      imageStream.addListener(listener);

      // Add timeout to prevent hanging
      await completer.future.timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          imageStream.removeListener(listener);
        },
      );
    } catch (e) {
      // Ignore preload errors - they're not critical
    }
  }
}
