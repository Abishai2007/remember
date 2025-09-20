import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:repository/repository.dart';

import '../../blocs/navigation/navigation_cubit.dart';
import '../../models/collections/collection.dart';
import '../../models/models.dart';
import '../../paths/paths.dart';
import '../box/base_verses_list.dart';
import '../box/default_verse_tile.dart';
import '../box/verses_tips_provider.dart';

class CollectionVersesList extends StatelessWidget {
  const CollectionVersesList({
    super.key,
    required this.collection,
  });

  final Collection collection;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Box>(
        valueListenable:
            I<Settings>().listenable(keys: Settings.VERSES_LIST_TIPS),
        builder: (context, bx, wdg) {
          final verses = collection.verses;
          final tips = VersesTipsProvider.getCollectionTips(context, verses);
          return BaseVersesList(
            verses: verses,
            tips: tips,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 0, bottom: 16.0),
            cacheExtent: 300.0, // Smaller cache for nested lists
            verseBuilder: (context, verse, height) => SimpleVerseTile(
              verse,
              height: height,
              onTap: () => _goToFlashcard(context, collection.id, verse),
              onLongPress: () => _goToFlashcardSecondary(context, collection.id, verse),
            ),
          );
        });
  }

  void _goToFlashcard(BuildContext ctx, int collectionId, Verse verse) {
    BlocProvider.of<NavigationCubit>(ctx).go(
        CollectionFlashcardPath(id: collectionId, verseId: verse.id),
        propagates: true);
  }

  void _goToFlashcardSecondary(BuildContext ctx, int collectionId, Verse verse) {
    BlocProvider.of<NavigationCubit>(ctx).go(
        CollectionFlashcardPath(id: collectionId, verseId: verse.id, secondary: true),
        propagates: true);
  }
}
