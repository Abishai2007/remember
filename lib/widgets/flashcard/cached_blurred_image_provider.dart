import 'dart:async';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:logging/logging.dart';
import 'package:flutter/painting.dart';
import 'dart:collection';

/// Parameters for compute-isolated blur operations
class _BlurParams {
  final Uint8List pixelData;
  final int width;
  final int height;
  final double blurSigma;
  
  const _BlurParams({
    required this.pixelData,
    required this.width,
    required this.height,
    required this.blurSigma,
  });
}

/// High-performance image provider that integrates blurred image caching 
/// directly with Flutter's image caching system
/// 
/// @deprecated This CPU-intensive implementation has been replaced by 
/// EfficientBlurContainer which uses GPU-accelerated ImageFiltered for 
/// significantly better performance. Use EfficientBlurContainer instead.
@Deprecated('Use EfficientBlurContainer instead for better performance')
class CachedBlurredImageProvider extends ImageProvider<CachedBlurredImageProvider> {
  const CachedBlurredImageProvider({
    required this.imageUrl,
    required this.blurSigma,
    this.scale = 1.0,
    this.maxCacheWidth,
    this.maxCacheHeight,
  });

  final String imageUrl;
  final double blurSigma;
  final double scale;
  final int? maxCacheWidth;
  final int? maxCacheHeight;

  static final _log = Logger('CachedBlurredImageProvider');
  
  // Static cache for blur operations to avoid duplicate processing
  static const int _maxCacheSize = 100;
  static final LinkedHashMap<String, Completer<ui.Image?>> _blurOperations = LinkedHashMap();

  @override
  Future<CachedBlurredImageProvider> obtainKey(ImageConfiguration configuration) {
    return SynchronousFuture<CachedBlurredImageProvider>(this);
  }

  @override
  ImageStreamCompleter loadImage(CachedBlurredImageProvider key, ImageDecoderCallback decode) {
    final codecFuture = _loadAsync(key, decode);
    return _BlurredImageStreamCompleter(
      codec: codecFuture,
      scale: key.scale,
      debugLabel: 'CachedBlurredImageProvider("${key.imageUrl}", blur: ${key.blurSigma})',
      informationCollector: () => <DiagnosticsNode>[
        DiagnosticsProperty<ImageProvider>('Image provider', this),
        DiagnosticsProperty<CachedBlurredImageProvider>('Image key', key),
      ],
    );
  }

  Future<ui.Codec> _loadAsync(CachedBlurredImageProvider key, ImageDecoderCallback decode) async {
    try {
      final blurredImage = await _getOrCreateBlurredImage(key);
      if (blurredImage == null) {
        throw Exception('Failed to create blurred image');
      }
      final byteData = await blurredImage.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw Exception('Failed to encode blurred image');
      }
      final bytes = byteData.buffer.asUint8List();
      final buffer = await ImmutableBuffer.fromUint8List(bytes);
      return await decode(buffer);
    } catch (e) {
      _log.warning('Error loading blurred image: $e');
      rethrow;
    }
  }

  Future<ui.Image?> _getOrCreateBlurredImage(CachedBlurredImageProvider key) async {
    final operationKey = '${key.imageUrl}_${key.blurSigma}';
    Completer<ui.Image?>? completer = _blurOperations[operationKey];

    if (completer != null) {
      // If exists, remove and re-add to mark as recently used (move to end of LinkedHashMap)
      _blurOperations.remove(operationKey);
      _blurOperations[operationKey] = completer;
      if (completer.isCompleted) {
        return completer.future;
      }
    } else {
      // If new, check for eviction before adding
      if (_blurOperations.length >= _maxCacheSize) {
        // Evict the oldest entry (first in LinkedHashMap)
        _blurOperations.remove(_blurOperations.keys.first);
      }
      completer = Completer<ui.Image?>();
      _blurOperations[operationKey] = completer;

      // Start the actual blurring process
      _createBlurredImage(key).then((blurredImage) {
        completer!.complete(blurredImage);
      }).catchError((e, st) {
        _log.warning('Error creating blurred image: $e');
        completer!.completeError(e, st);
        // Remove from cache on error so it can be retried
        _blurOperations.remove(operationKey);
      });
    }
    return completer.future;
  }

  

  /// Create blurred image with optimizations
  Future<ui.Image?> _createBlurredImage(CachedBlurredImageProvider key) async {
    try {
      // Load original image using CachedNetworkImage's caching
      final originalImageProvider = CachedNetworkImageProvider(
        key.imageUrl,
        maxWidth: key.maxCacheWidth,
        maxHeight: key.maxCacheHeight,
      );
      
      final imageStream = originalImageProvider.resolve(const ImageConfiguration());
      final completer = Completer<ui.Image>();
      late ImageStreamListener listener;

      listener = ImageStreamListener((ImageInfo info, bool synchronousCall) {
        imageStream.removeListener(listener);
        completer.complete(info.image);
      }, onError: (exception, stackTrace) {
        imageStream.removeListener(listener);
        completer.completeError(exception);
      });

      imageStream.addListener(listener);

      final originalImage = await completer.future.timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          imageStream.removeListener(listener);
          throw TimeoutException('Image loading timed out', const Duration(seconds: 10));
        },
      );

      // Apply blur effect efficiently
      return await _applyBlurEffect(originalImage, key.blurSigma);
    } catch (e) {
      _log.warning('Error creating blurred image for ${key.imageUrl}: $e');
      return null;
    }
  }

  /// Apply blur effect with enhanced ANR prevention
  Future<ui.Image> _applyBlurEffect(ui.Image originalImage, double blurSigma) async {
    try {
      // Extract raw pixel data from ui.Image on main thread
      final ByteData? byteData = await originalImage.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (byteData == null) {
        throw Exception('Failed to extract pixel data from image');
      }
      
      // Enhanced ANR prevention: Use compute for heavy blur operations on pixel data
      final blurredPixels = await compute(_computeBlurEffect, _BlurParams(
        pixelData: byteData.buffer.asUint8List(),
        width: originalImage.width,
        height: originalImage.height,
        blurSigma: blurSigma,
      ));
      
      // Reconstruct ui.Image from blurred pixel data on main thread
      final completer = Completer<ui.Image>();
      ui.decodeImageFromPixels(
        blurredPixels,
        originalImage.width,
        originalImage.height,
        ui.PixelFormat.rgba8888,
        completer.complete,
      );
      return await completer.future;
    } catch (e) {
      _log.warning('Error preparing image data for blur: $e');
      rethrow;
    }
  }

  /// Static method for compute isolation - prevents ANR completely
  static Uint8List _computeBlurEffect(_BlurParams params) {
    final pixelData = params.pixelData;
    final width = params.width;
    final height = params.height;
    final blurSigma = params.blurSigma.clamp(0.5, 25.0); // Prevent excessive blur
    
    // Simple box blur implementation for isolate-safe blur
    final radius = (blurSigma * 2).round().clamp(1, 25);
    final blurredPixels = Uint8List.fromList(pixelData);
    
    // Horizontal pass
    _applyHorizontalBlur(blurredPixels, width, height, radius);
    
    // Vertical pass  
    _applyVerticalBlur(blurredPixels, width, height, radius);
    
    return blurredPixels;
  }
  
  /// Apply horizontal blur pass
  static void _applyHorizontalBlur(Uint8List pixels, int width, int height, int radius) {
    final temp = Uint8List(pixels.length);
    
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        int r = 0, g = 0, b = 0, a = 0;
        int count = 0;
        
        for (int dx = -radius; dx <= radius; dx++) {
          final nx = (x + dx).clamp(0, width - 1);
          final idx = (y * width + nx) * 4;
          
          r += pixels[idx];
          g += pixels[idx + 1];
          b += pixels[idx + 2];
          a += pixels[idx + 3];
          count++;
        }
        
        final idx = (y * width + x) * 4;
        temp[idx] = r ~/ count;
        temp[idx + 1] = g ~/ count;
        temp[idx + 2] = b ~/ count;
        temp[idx + 3] = a ~/ count;
      }
    }
    
    // Copy back
    for (int i = 0; i < pixels.length; i++) {
      pixels[i] = temp[i];
    }
  }
  
  /// Apply vertical blur pass
  static void _applyVerticalBlur(Uint8List pixels, int width, int height, int radius) {
    final temp = Uint8List(pixels.length);
    
    for (int x = 0; x < width; x++) {
      for (int y = 0; y < height; y++) {
        int r = 0, g = 0, b = 0, a = 0;
        int count = 0;
        
        for (int dy = -radius; dy <= radius; dy++) {
          final ny = (y + dy).clamp(0, height - 1);
          final idx = (ny * width + x) * 4;
          
          r += pixels[idx];
          g += pixels[idx + 1];
          b += pixels[idx + 2];
          a += pixels[idx + 3];
          count++;
        }
        
        final idx = (y * width + x) * 4;
        temp[idx] = r ~/ count;
        temp[idx + 1] = g ~/ count;
        temp[idx + 2] = b ~/ count;
        temp[idx + 3] = a ~/ count;
      }
    }
    
    // Copy back
    for (int i = 0; i < pixels.length; i++) {
      pixels[i] = temp[i];
    }
  }

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) return false;
    return other is CachedBlurredImageProvider &&
           other.imageUrl == imageUrl &&
           other.blurSigma == blurSigma &&
           other.scale == scale &&
           other.maxCacheWidth == maxCacheWidth &&
           other.maxCacheHeight == maxCacheHeight;
  }

  @override
  int get hashCode => Object.hash(
    imageUrl,
    blurSigma,
    scale,
    maxCacheWidth,
    maxCacheHeight,
  );

  @override
  String toString() => '${objectRuntimeType(this, 'CachedBlurredImageProvider')}'
      '("$imageUrl", blur: $blurSigma, scale: $scale)';
}



class _BlurredImageStreamCompleter extends ImageStreamCompleter {
  _BlurredImageStreamCompleter({
    required Future<ui.Codec> codec,
    required double scale,
    required String debugLabel,
    InformationCollector? informationCollector,
  }) {
    codec.then((c) async {
      final frameInfo = await c.getNextFrame();
      setImage(ImageInfo(image: frameInfo.image, scale: scale));
    }).catchError((e, st) {
      reportError(
        exception: e,
        stack: st,
        context: ErrorDescription('loading blurred image'),
        silent: true,
      );
    });
  }
}
