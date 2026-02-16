import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/paths/paths.dart';
import 'package:remem_me/services/home_flashcard_service.dart';
import 'package:remem_me/services/rating_service.dart';
import 'package:remem_me/widgets/button/rating_fab.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:repository/repository.dart';

import '../../blocs/text_to_speech/tts_handler.dart';

class BoxFabRow extends StatelessWidget {
  const BoxFabRow({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TabBloc, TabState>(
        builder: (context, tabState) =>
            BlocBuilder<OrderedVersesBloc, OrderedVersesState>(
                bloc: OrderedVersesBloc.from(tabState),
                builder: (context, versesState) {
                  final isNotEmpty = versesState is OrderSuccess &&
                      versesState.verses.isNotEmpty;
                  var box = tabState.isBoxed ? tabState.box : VerseBox.ALL;
                  final primary = Theme.of(context).colorScheme.primaryFixed;
                  final hasCurrentAccount = I<CurrentAccount>().id > -1;
                  final hasRatingFab = _hasRatingFab();
                  if (!hasCurrentAccount) {
                    return ButtonRow(center: [const HelpButton('accounts/')]);
                  } else {
                    switch (box) {
                      case VerseBox.DUE:
                        return isNotEmpty
                            ? ButtonRow(
                                left: [const HelpButton('study/')],
                                center: [
                                  const BoxFabTts(),
                                  if (hasRatingFab) const RatingFab(),
                                  BoxFabReview(backgroundColor: primary),
                                ],
                                right: [const StreakButton()],
                              )
                            : hasRatingFab
                                ? ButtonRow(
                                    left: [const HelpButton('study/')],
                                    center: [const RatingFab()],
                                    right: [const StreakButton()],
                                  )
                                : ButtonRow(
                                    center: [
                                      const HelpButton('study/'),
                                      StreakButton()
                                    ],
                                  );
                      case VerseBox.KNOWN:
                        return isNotEmpty
                            ? ButtonRow(
                                left: [const HelpButton('study/')],
                                center: [
                                  const BoxFabTts(),
                                  if (hasRatingFab) const RatingFab(),
                                  BoxFabInverse(backgroundColor: primary),
                                ],
                              )
                            : hasRatingFab
                                ? ButtonRow(
                                    left: [const HelpButton('study/')],
                                    center: [const RatingFab()],
                                  )
                                : ButtonRow(
                                    center: [const HelpButton('study/')],
                                  );
                      case VerseBox.NEW:
                        return ButtonRow(
                          left: [const HelpButton('verses/')],
                          center: [
                            if (isNotEmpty)
                              const BoxFabTts()
                            else
                              const BoxFabCollections(),
                            if (hasRatingFab) const RatingFab(),
                            BoxFabAdd(backgroundColor: primary),
                          ],
                        );
                      case VerseBox.ALL:
                        return ButtonRow(
                          left: [const HelpButton('verses/')],
                          center: [
                            if (isNotEmpty) const BoxFabTts(),
                            const BoxFabAdd(),
                            if (isNotEmpty) const BoxFabReview(),
                          ],
                        );
                    }
                  }
                }));
  }

  bool _hasRatingFab() {
    return !kIsWeb &&
        RatingService().isReadyForRating() &&
        !RatingService().isRatingDone();
  }
}

/// FloatingActionButton that is aware of which box it is used on
abstract class BoxFab extends StatelessWidget {
  final Color? backgroundColor;

  const BoxFab({super.key, this.backgroundColor});

  @override
  Widget build(BuildContext context) => BlocBuilder<TabBloc, TabState>(
          builder: (BuildContext ctx, TabState state) {
        return buildWithBloc(ctx, OrderedVersesBloc.from(state));
      });

  Widget buildWithBloc(BuildContext ctx, OrderedVersesBloc bloc);

  CircleBorder border(BuildContext ctx) {
    return const CircleBorder(
        side: BorderSide(width: 4.0, color: Colors.white38));
  }
}

class BoxFabAdd extends BoxFab {
  const BoxFabAdd({super.key, super.backgroundColor});

  @override
  Widget buildWithBloc(BuildContext ctx, OrderedVersesBloc bloc) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return FloatingActionButton(
          key: const Key('addBtn'),
          heroTag: 'addBtn',
          onPressed: () {
            BlocProvider.of<NavigationCubit>(ctx).go(HomeCreatePath());
          },
          backgroundColor: backgroundColor,
          tooltip: L10n.of(ctx).t8('Verse.add'),
          child: const Icon(
            Icons.add_rounded,
          ),
        );
      },
    );
  }
}

class BoxFabReview extends BoxFab {
  const BoxFabReview({super.key, super.backgroundColor});

  @override
  Widget buildWithBloc(BuildContext ctx, OrderedVersesBloc bloc) {
    return BlocBuilder<SelectionBloc, SelectionState>(
        builder: (context, selectionState) {
      return FloatingActionButton(
        key: const Key('reviewBtn'),
        heroTag: 'reviewBtn',
        onPressed: () {
          final state = bloc.state;
          if (state is OrderSuccess && state.verses.isNotEmpty) {
            if (selectionState.selection.isNotEmpty) {
              BlocProvider.of<SelectionBloc>(ctx).add(SelectionCleared());
            }
            var (verses, index) = HomeFlashcardService.resolveVersesAndIndex(
              state.verses,
              selectionState.selection,
              I<CurrentAccount>().reviewBatch,
            );
            if (state.order == VerseOrder.RANDOM) {
              final targetId = verses[index].id;
              verses.shuffle();
              index = verses.indexWhere((v) => v.id == targetId);
            }
            BlocProvider.of<FlashcardBloc>(ctx).add(FlashcardLoaded(
                verses: verses, box: bloc.box, inverse: false, index: index));
            I<NavigationCubit>().go(
                HomeFlashcardPath(id: verses[index].id),
                propagates: false);
          }
        },
        backgroundColor: backgroundColor,
        tooltip: L10n.of(ctx).t8('Button.reviewPassages'),
        shape: selectionState.selection.isEmpty ? null : border(context),
        child: const SvgAsset('cards_outline', height: 20),
      );
    });
  }
}

class BoxFabInverse extends BoxFab {
  const BoxFabInverse({super.key, super.backgroundColor});

  @override
  Widget buildWithBloc(BuildContext ctx, OrderedVersesBloc bloc) {
    return BlocBuilder<SelectionBloc, SelectionState>(
        builder: (context, selectionState) {
      return FloatingActionButton(
        key: const Key('inverseBtn'),
        heroTag: 'inverseBtn',
        onPressed: () {
          final state = bloc.state;
          if (state is OrderSuccess && state.verses.isNotEmpty) {
            if (selectionState.selection.isNotEmpty) {
              BlocProvider.of<SelectionBloc>(ctx).add(SelectionCleared());
            }
            final selection = selectionState.selection;
            final batchSize = I<CurrentAccount>().inverseLimit;
            List<Verse> verses;
            int index = 0;
            if (selection.length > 1) {
              // Multi selection: only selected verses, shuffled
              verses = state.verses
                  .where((v) => selection.containsKey(v.id))
                  .toList()
                ..shuffle();
            } else if (selection.length == 1) {
              // Single selection: selected verse first, random sample of rest
              final pool = state.verses
                  .where((v) => !selection.containsKey(v.id))
                  .toList();
              final companionCount = HomeFlashcardService.inverseCompanionCount(batchSize, pool.length);
              verses = HomeFlashcardService.randomSample(pool, companionCount);
              verses.insert(0, selection.values.first);
            } else {
              // No selection: random sample from all verses
              verses = HomeFlashcardService.randomSample(
                  state.verses, batchSize > 0 ? batchSize : state.verses.length);
            }
            if (verses.isEmpty) return;
            BlocProvider.of<FlashcardBloc>(ctx).add(FlashcardLoaded(
                verses: verses, box: bloc.box, inverse: true, index: index));
            I<NavigationCubit>().go(HomeFlashcardPath(id: verses[index].id));
          }
        },
        backgroundColor: backgroundColor,
        tooltip: L10n.of(ctx).t8('Button.reviewReferences'),
        shape: selectionState.selection.isEmpty ? null : border(context),
        child: const SvgAsset('cards_filled', height: 20),
      );
    });
  }
}

class BoxFabTts extends BoxFab {
  const BoxFabTts({super.key, super.backgroundColor});

  @override
  Widget buildWithBloc(BuildContext ctx, OrderedVersesBloc bloc) {
    return BlocBuilder<SelectionBloc, SelectionState>(
        builder: (context, selectionState) {
      return FloatingActionButton(
        key: const Key('ttsBtn'),
        heroTag: 'ttsBtn',
        onPressed: () {
          final verses = [...(bloc.state as OrderSuccess).verses];
          final selection = selectionState.selection;
          int index = 0;
          if (selection.isNotEmpty) {
            index = verses.indexWhere((v) => selection.containsKey(v.id));
            if (index < 0) index = 0;
            BlocProvider.of<SelectionBloc>(ctx).add(SelectionCleared());
          }
          I<TtsHandler>()
            ..setUp(verses, index: index, box: bloc.box)
            ..play();
        },
        backgroundColor: backgroundColor,
        tooltip: L10n.of(ctx).t8('Button.play'),
        shape: selectionState.selection.isEmpty ? null : border(context),
        child: const Icon(
          Icons.play_arrow_rounded,
        ),
      );
    });
  }
}

class BoxFabCollections extends BoxFab {
  const BoxFabCollections({super.key, super.backgroundColor});

  @override
  Widget buildWithBloc(BuildContext ctx, OrderedVersesBloc bloc) {
    return FloatingActionButton(
      key: const Key('collectionsBtn'),
      heroTag: 'collectionsBtn',
      onPressed: () {
        BlocProvider.of<NavigationCubit>(ctx).go(CollectionsPath());
      },
      backgroundColor: backgroundColor,
      tooltip: L10n.of(ctx).t8('Collections.title'),
      child: const Icon(
        Icons.collections_bookmark_rounded,
      ),
    );
  }
}
