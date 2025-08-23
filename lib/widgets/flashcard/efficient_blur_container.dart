import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:logging/logging.dart';
import '../../util/web_performance_tracker.dart';

/// Efficient blur container using Flutter's native ImageFiltered widget
/// This replaces the CPU-intensive pixel-based blur with GPU-accelerated blur
class EfficientBlurContainer extends StatelessWidget {
  static final _log = Logger('EfficientBlurContainer');

  const EfficientBlurContainer({
    super.key,
    required this.imageUrl,
    this.blurSigma = 10.0,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.placeholderColor,
    this.errorWidget,
  });

  final String imageUrl;
  final double blurSigma;
  final BoxFit fit;
  final Alignment alignment;
  final Color? placeholderColor;
  final Widget? errorWidget;

  @override
  Widget build(BuildContext context) {
    _log.info('Building efficient blur for: $imageUrl');
    WebPerformanceTracker.markStart('blur-$imageUrl');

    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          fit: StackFit.expand,
          children: [
            // Placeholder color while image loads
            if (placeholderColor != null)
              Container(color: placeholderColor),
            
            // Main blurred image using ImageFiltered
            ClipRect(
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(
                  sigmaX: blurSigma,
                  sigmaY: blurSigma,
                  tileMode: TileMode.clamp,
                ),
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: fit,
                  alignment: alignment,
                  width: constraints.maxWidth,
                  height: constraints.maxHeight,
                  placeholder: (context, url) => Container(
                    color: placeholderColor ?? Colors.grey[300],
                  ),
                  errorWidget: (context, url, error) {
                    _log.warning('Error loading image for blur: $error');
                    WebPerformanceTracker.markEnd('blur-$imageUrl');
                    return errorWidget ?? const SizedBox.shrink();
                  },
                  imageBuilder: (context, imageProvider) {
                    // Track when blur is actually rendered
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      WebPerformanceTracker.markEnd('blur-$imageUrl');
                      
                      // Calculate and track blur performance
                      final startTime = WebPerformanceTracker.getStartTime('blur-$imageUrl');
                      if (startTime != null) {
                        final duration = DateTime.now().millisecondsSinceEpoch - startTime;
                        WebPerformanceTracker.trackBlurPerformance(imageUrl, duration);
                      }
                      
                      _log.info('Efficient blur completed for: $imageUrl');
                    });
                    return Image(
                      image: imageProvider,
                      fit: fit,
                      alignment: alignment,
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Preload helper for efficient blur
class EfficientBlurPreloader {
  static final _log = Logger('EfficientBlurPreloader');

  /// Preload images that will be blurred to improve performance
  static Future<void> preloadBlurredImages(
    BuildContext context,
    List<String> imageUrls,
  ) async {
    if (imageUrls.isEmpty) return;

    _log.info('Preloading ${imageUrls.length} images for blur');
    
    // Process in batches to avoid memory spikes
    const batchSize = 3;
    for (int i = 0; i < imageUrls.length; i += batchSize) {
      final batch = imageUrls.skip(i).take(batchSize);
      final futures = batch.map((url) => 
        precacheImage(
          CachedNetworkImageProvider(url),
          context,
          onError: (exception, stackTrace) {
            _log.warning('Failed to preload image $url: $exception');
          },
        ),
      );
      
      await Future.wait(futures, eagerError: false);
      
      // Small delay between batches
      if (i + batchSize < imageUrls.length) {
        await Future.delayed(const Duration(milliseconds: 50));
      }
    }
    
    _log.info('Preloading completed');
  }
}