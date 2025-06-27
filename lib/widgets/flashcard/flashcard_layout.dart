import 'dart:ui' as ui;
import 'package:app_core/app_core.dart';
import 'package:blur/blur.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/blocs/blocs.dart';

import '../../theme.dart';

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
        splashColor: Colors.white.withOpacity(0.1),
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
    // Use RepaintBoundary with a unique key to cache the blur effect
    // This prevents recalculation of the blur during animations
    return RepaintBoundary(
      key: ValueKey('blurred_${run.verse.image}'),
      child: Blur(
        blur: 2.5,
        blurColor: Colors.black,
        child: imageBackground(),
      ),
    );
  }

  Widget imageBackground() {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
            fit: BoxFit.cover,
            image: CachedNetworkImageProvider(
              run.verse
                  .image!, // todo: if isWeb use CORS proxy, encode URL as query param using Uri.encodeComponent
            )),
      ),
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
}
