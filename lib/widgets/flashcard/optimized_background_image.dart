import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:logging/logging.dart';
import 'efficient_blur_container.dart';
import 'package:cached_network_image_platform_interface/cached_network_image_platform_interface.dart';

/// Optimized background image widget using native Flutter image caching
class OptimizedBackgroundImage extends StatelessWidget {
  static final _log = Logger('OptimizedBackgroundImage');

  const OptimizedBackgroundImage({
    super.key,
    required this.imageUrl,
    this.isBlurred = false,
    this.blurSigma = 10.0,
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
    _log.info('Building efficient blurred image for: $imageUrl');
    return RepaintBoundary(
      key: ValueKey('optimized_blurred_$imageUrl'),
      child: SizedBox.expand(
        child: EfficientBlurContainer(
          imageUrl: imageUrl,
          blurSigma: blurSigma,
          fit: fit,
          placeholderColor: placeholderColor,
          errorWidget: Container(
            color: placeholderColor ?? Colors.grey[800],
          ),
        ),
      ),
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

