import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_core/app_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/text_to_speech/tts.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/routers/app_route_path.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'dart:math';

import '../../blocs/text_to_speech/tts_handler.dart';

class BoxFabRow extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return Builder(builder: (context) {
      final Box tab = context.watch<TabBloc>().state;
      final bool isBoxedView =
          context.watch<TaggedVersesBloc>().state.isBoxedView;
      var buttons = <Widget>[];
      if (isBoxedView) {
        switch (tab) {
          case Box.NEW:
            buttons = [BoxFabTts(), const SizedBox(width: 10), BoxFabAdd()];
            break;
          case Box.DUE:
            buttons = [BoxFabTts(), const SizedBox(width: 10), BoxFabReview()];
            break;
          case Box.KNOWN:
            buttons = [BoxFabTts(), const SizedBox(width: 10), BoxFabInverse()];
            break;
          default:
            break;
        }
      } else {
        buttons = [BoxFabTts(), const SizedBox(width: 10), BoxFabAdd()];
      }
      return Row(mainAxisSize: MainAxisSize.min, children: buttons);
    });
  }
}

/// FloatingActionButton that is aware of which box it is used on
abstract class BoxFab extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) =>
      BlocBuilder<TabBloc, Box>(builder: (BuildContext ctx, Box state) {
        return buildWithBloc(ctx, OrderedVersesBloc.from(ctx, state));
      });

  Widget buildWithBloc(BuildContext ctx, OrderedVersesBloc bloc);
}

class BoxFabAdd extends BoxFab {
  @override
  Widget buildWithBloc(BuildContext ctx, OrderedVersesBloc bloc) {
    return FloatingActionButton(
      heroTag: 'addBtn',
      onPressed: () {
        BlocProvider.of<NavigationCubit>(ctx).go(HomePath(activity: 'add'));
      },
      backgroundColor: Theme.of(ctx).colorScheme.secondary,
      tooltip: L10n.of(ctx).t8('Verse.add'),
      child: const Icon(
        Icons.add_rounded,
        color: Colors.white,
      ),
    );
  }
}

class BoxFabReview extends BoxFab {
  @override
  Widget buildWithBloc(BuildContext ctx, OrderedVersesBloc bloc) {
    return FloatingActionButton(
      heroTag: 'reviewBtn',
      onPressed: () {
        final verses = [...(bloc.state as OrderSuccess).verses];
        BlocProvider.of<FlashcardBloc>(ctx).add(
            MultiFlashcardLoaded(verses: verses, box: Box.DUE, inverse: false));
        BlocProvider.of<NavigationCubit>(ctx).go(HomePath(id: verses.first.id));
      },
      backgroundColor: Theme.of(ctx).colorScheme.secondary,
      child: const SvgAsset('cards_outline', height: 20, color: Colors.white),
    );
  }
}

class BoxFabInverse extends BoxFab {
  @override
  Widget buildWithBloc(BuildContext ctx, OrderedVersesBloc bloc) {
    return FloatingActionButton(
      heroTag: 'inverseBtn',
      onPressed: () {
        final verses = [...(bloc.state as OrderSuccess).verses]..shuffle();
        BlocProvider.of<FlashcardBloc>(ctx).add(MultiFlashcardLoaded(
            verses: verses.sublist(0, min(verses.length, 7)),
            box: Box.KNOWN,
            inverse: true));
        BlocProvider.of<NavigationCubit>(ctx).go(HomePath(id: verses.first.id));
      },
      backgroundColor: Theme.of(ctx).colorScheme.secondary,
      child: const SvgAsset('cards_filled', height: 20, color: Colors.white),
    );
  }
}

class BoxFabTts extends BoxFab {
  @override
  Widget buildWithBloc(BuildContext ctx, OrderedVersesBloc bloc) {
    return FloatingActionButton(
      heroTag: 'ttsBtn',
      onPressed: () {
        TtsHandler()
          ..setUp([...(bloc.state as OrderSuccess).verses])
          ..play();
      },
      // backgroundColor: AppTheme.dark.backgroundColor,
      child: const Icon(
        Icons.play_arrow_rounded,
        color: Colors.white,
      ),
    );
  }
}
