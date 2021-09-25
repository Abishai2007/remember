import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/text_to_speech/tts.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/routers/app_route_path.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'dart:math';

class BoxFabRow extends StatelessWidget {
  Widget build(BuildContext ctx) {
    return BlocBuilder<TabBloc, Box>(builder: (BuildContext ctx, Box state) {
      var buttons = <Widget>[];
      switch (state) {
        case Box.NEW:
          buttons = [BoxFabTts(), SizedBox(width: 10), BoxFabAdd()];
          break;
        case Box.DUE:
          buttons = [BoxFabTts(), SizedBox(width: 10), BoxFabReview()];
          break;
        case Box.KNOWN:
          buttons = [BoxFabTts(), SizedBox(width: 10), BoxFabInverse()];
          break;
        case Box.ALL:
          // TODO: SpeedDial? https://pub.dev/packages/flutter_speed_dial
          break;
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
      child: Icon(
        Icons.add_rounded,
        color: Colors.white,
      ),
      tooltip: L10n.of(ctx)!.t8('Verse.add'),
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
        BlocProvider.of<FlashcardBloc>(ctx).add(MultiFlashcardLoaded(
            verses: verses,
            box: Box.DUE,
            inverse: false));
        BlocProvider.of<NavigationCubit>(ctx).go(HomePath(id: verses.first.id));
        //appBeamer.currentState!.routerDelegate
         //   .beamToNamed(AppLocation.flashcards);
      },
      backgroundColor: Theme.of(ctx).colorScheme.secondary,
      child: SvgAsset('cards_outline', height: 20, color: Colors.white),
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
      child: SvgAsset('cards_filled', height: 20, color: Colors.white),
    );
  }
}

class BoxFabTts extends BoxFab {
  @override
  Widget buildWithBloc(BuildContext ctx, OrderedVersesBloc bloc) {
    return FloatingActionButton(
      heroTag: 'ttsBtn',
      onPressed: () {
        BlocProvider.of<TtsBloc>(ctx).add(TtsStarted(
            verses: [...(bloc.state as OrderSuccess).verses], index: 0));
      },
      // backgroundColor: AppTheme.dark.backgroundColor,
      child: Icon(
        Icons.play_arrow_rounded,
        color: Colors.white,
      ),
    );
  }
}
