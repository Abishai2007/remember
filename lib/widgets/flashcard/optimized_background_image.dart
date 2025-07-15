import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:logging/logging.dart';
import 'cached_blurred_image_provider.dart';
import 'package:cached_network_image_platform_interface/cached_network_image_platform_interface.dart';

/// Optimized background image widget using native Flutter image caching
class OptimizedBackgroundImage extends StatelessWidget {
  static final _log = Logger('OptimizedBackgroundImage');

  const OptimizedBackgroundImage({
    super.key,
    required this.imageUrl,
    this.isBlurred = false,
    this.blurSigma = 2.5,
    this.fit = BoxFit.cover,
    this.placeholderColor,
  });

  final String imageUrl;
  final bool isBlurred;
  final double blurSigma;
  final BoxFit fit;
  final Color? placeholderColor;

  @override
  Widget build(BuildContext context) {
    if (isBlurred) {
      return _buildBlurredImage();
    } else {
      return _buildRegularImage();
    }
  }

  Widget _buildBlurredImage() {
    _log.info('_buildBlurredImage $imageUrl');
    return _BlurredImageWithPlaceholder(
      imageUrl: imageUrl,
      blurSigma: blurSigma,
      fit: fit,
      alignment: Alignment.bottomCenter,
      placeholderColor: placeholderColor,
      maxCacheWidth: 800,
      maxCacheHeight: 800,
    );
  }

  Widget _buildRegularImage() {
    return RepaintBoundary(
        key: ValueKey('optimized_regular_$imageUrl'),
        child: SizedBox.expand(
            child: CachedNetworkImage(
          fit: fit,
          errorWidget: (ctx, url, err) => const SizedBox.shrink(),
          imageUrl: imageUrl,
          imageRenderMethodForWeb: ImageRenderMethodForWeb.HttpGet,
        )));
  }
}

class _BlurredImageWithPlaceholder extends StatelessWidget {
  const _BlurredImageWithPlaceholder({
    required this.imageUrl,
    required this.blurSigma,
    required this.fit,
    required this.alignment,
    this.placeholderColor,
    this.maxCacheWidth,
    this.maxCacheHeight,
  });

  final String imageUrl;
  final double blurSigma;
  final BoxFit fit;
  final Alignment alignment;
  final Color? placeholderColor;
  final int? maxCacheWidth;
  final int? maxCacheHeight;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
        key: ValueKey('optimized_blurred_${imageUrl}'),
        child: SizedBox.expand(child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
          return Stack(children: [
            // Placeholder: unblurred image
            Positioned.fill(
                child: CachedNetworkImage(
              errorWidget: (ctx, url, err) => const SizedBox.shrink(),
              imageUrl: imageUrl,
              imageRenderMethodForWeb: ImageRenderMethodForWeb.HttpGet,
              fit: fit,
              alignment: alignment,
              width: constraints.maxWidth,
              height: constraints.maxHeight,
            )),
            // Blurred image, visible only when loaded
            Positioned.fill(
                child: Image(
              errorBuilder: (ctx, err, stack) => const SizedBox.shrink(),
              image: CachedBlurredImageProvider(
                imageUrl: imageUrl,
                blurSigma: blurSigma,
                maxCacheWidth: maxCacheWidth,
                maxCacheHeight: maxCacheHeight,
              ),
              fit: fit,
              alignment: alignment,
              width: constraints.maxWidth,
              height: constraints.maxHeight,
            )),
          ]);
        })));
  }
}
