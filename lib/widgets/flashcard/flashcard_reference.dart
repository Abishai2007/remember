import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/services/text_service.dart';

import '../../models/models.dart';
import '../../services/verse_service.dart';
import '../../theme.dart';
import '../audio/audio.dart';
import 'flashcard.dart';

class FlashcardReference extends FlashcardLayout {
  final GlobalKey<VoiceRecorderState>? voiceRecorderKey;
  final void Function()? onHint;

  const FlashcardReference({
    super.key,
    this.voiceRecorderKey,
    required run,
    onTap,
    onLongPress,
    this.onHint,
  }) : super(run: run, onTap: onTap, onLongPress: onLongPress);

  @override
  final gradientBegin = Alignment.topLeft;
  @override
  final gradientEnd = Alignment.bottomRight;

  @override
  Widget content(BuildContext ctx) {
    final account = di<CurrentAccount>();
    final textDirection = account.langRefDirection;
    final withSubtitle = run.hinting == null ||
        run.hinting!.contains(FlashcardHint.subtitle) ||
        run.single;
    final withTags = run.hinting == null ||
        run.hinting!.contains(FlashcardHint.tags) ||
        run.single;
    final withBeginning =
        run.hinting != null && run.hinting!.contains(FlashcardHint.beginning);
    final hintsEnabled = !run.inverse && !run.reverse;
    return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Stack(alignment: AlignmentDirectional.topCenter, children: [
          Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (run.verse.source != null) ...[
                  _source(),
                  const SizedBox(height: 8.0, width: double.infinity),
                ],
                _title(textDirection),
                const SizedBox(height: 8.0, width: double.infinity),
                _subtitle(textDirection, withSubtitle),
                const SizedBox(height: 16.0, width: double.infinity),
                _tags(ctx, withTags),
                const SizedBox(height: 16.0, width: double.infinity),
                _beginning(account, withBeginning),
              ]),
          if (hintsEnabled) Positioned(top: 0, child: _hintButton(ctx)),
          if (voiceRecorderKey != null)
            Positioned(bottom: 0, child: VoiceRecorder(key: voiceRecorderKey))
        ]));
  }

  Text _source() {
    return Text(run.verse.source!,
        style: AppTheme.dark.textTheme.titleMedium!.copyWith(
            color: Colors.white70,
            fontSize: 18.0,
            fontWeight: FontWeight.w500,
            shadows: textShadows()));
  }

  Text _title(TextDirection textDirection) {
    return Text(VerseService().title(run.verse),
        textDirection: textDirection,
        style: AppTheme.dark.textTheme.titleLarge!.copyWith(
            color: Colors.white,
            fontSize: 22.0,
            fontWeight: FontWeight.w600,
            shadows: textShadows()));
  }

  Text _subtitle(TextDirection textDirection, bool withSubtitle) {
    return Text(VerseService().subtitle(run.verse),
        textDirection: textDirection,
        style: AppTheme.dark.textTheme.titleMedium!.copyWith(
            fontSize: 18.0,
            fontWeight: FontWeight.w600,
            color: withSubtitle ? Colors.white : Colors.transparent,
            shadows: withSubtitle ? textShadows() : null));
  }

  Wrap _tags(BuildContext ctx, bool withTags) {
    return Wrap(
        spacing: 8.0,
        alignment: WrapAlignment.center,
        children: run.verse.tags.values
            .map(
              (tag) => Chip(
                side: BorderSide.none,
                label: Text(
                  tag ?? '',
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                labelStyle: TextStyle(color: withTags ? Colors.white : Colors.transparent),
                backgroundColor: withTags ?
                    Theme.of(ctx).colorScheme.outline.withOpacity(0.38) : null,
              ),
            )
            .toList());
  }

  Text _beginning(CurrentAccount account, bool withBeginning) {
    return Text(TextService().beginning(run.verse.passage),
        textDirection: account.languageDirection,
        style: AppTheme.dark.textTheme.titleSmall!.copyWith(
            fontFamily: account.font,
            color: withBeginning ? Colors.white : Colors.transparent,
            shadows: withBeginning ? textShadows() : null));
  }

  @override
  List<Widget> backgroundLayers() {
    final layers = <Widget>[];
    layers.add(levelBackground());
    if (run.verse.image != null) {
      layers.add(imageBackground());
    }
    return layers;
  }

  Center _hintButton(BuildContext ctx) {
    return Center(
        child: Ink(
            decoration: ShapeDecoration(
                color: AppTheme.dark.colorScheme.surface.withOpacity(0.12),
                shape: const CircleBorder()),
            child: IconButton(
                iconSize: 28,
                tooltip:
                    '${L10n.of(ctx).t8('Flashcard.hint')} ${kIsWeb ? '⏏️' : '␣'}',
                icon: Icon(
                  Icons.tips_and_updates_rounded,
                  color: Colors.white.withOpacity(0.64),
                ),
                onPressed: onHint)));
  }
}
