import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/models/models.dart';

import 'package:remem_me/widgets/box/verse_tile.dart';

import '../settings/tip_tile.dart';
import '../zoom/zoom_cubit.dart';

/// Base widget for displaying lists of verses with tips
/// Provides common functionality for VersesList and CollectionVersesList
class BaseVersesList extends StatelessWidget {
  static final _log = Logger('BaseVersesList');
  final List<Verse> verses;
  final List<Tip> tips;
  final Widget Function(BuildContext context, Verse verse, double height)
      verseBuilder;
  final ScrollController? scrollController;
  final EdgeInsets? padding;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final double cacheExtent;

  const BaseVersesList({
    super.key,
    required this.verses,
    required this.tips,
    required this.verseBuilder,
    this.scrollController,
    this.padding,
    this.shrinkWrap = false,
    this.physics,
    this.cacheExtent = 500.0,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ZoomCubit, double>(
        bloc: I<ZoomCubit>(),
        builder: (context, textScaleFactor) => ListView.builder(
              controller: scrollController,
              shrinkWrap: shrinkWrap,
              physics: physics,
              padding: padding ?? const EdgeInsets.only(top: 0, bottom: 128),
              itemCount: verses.length + tips.length,
              // Performance optimizations
              addAutomaticKeepAlives: false,
              addRepaintBoundaries: true,
              addSemanticIndexes: false,
              cacheExtent: cacheExtent,
              itemExtentBuilder: (int i, _) => _itemHeight(i, textScaleFactor),
              itemBuilder: (BuildContext ctx, int i) {
                if (i < tips.length) {
                  return TipTile(tips[i],
                      height: _itemHeight(i, textScaleFactor));
                }

                final verseIndex = i - tips.length;
                if (verseIndex >= 0 && verseIndex < verses.length) {
                  return RepaintBoundary(
                    key: ValueKey('verse_${verses[verseIndex].id}'),
                    child: verseBuilder(ctx, verses[verseIndex],
                        _itemHeight(i, textScaleFactor)),
                  );
                }

                // Fallback for out-of-bounds indices (should not happen with correct itemCount)
                return const SizedBox.shrink();
              },
            ));
  }

  double _itemHeight(int i, double textScaleFactor) {
    const minHeight = 56.0;

    // Bounds checking to prevent IndexError
    if (i < tips.length) {
      return math.max(minHeight, TipTile.tipHeight(textScaleFactor));
    }

    i = i - tips.length;
    if (i >= 0 && i < verses.length) {
      return math.max(
          minHeight, VerseTile.verseHeight(textScaleFactor, verses[i]));
    }

    // Fallback for out-of-bounds indices
    return minHeight;
  }
}
