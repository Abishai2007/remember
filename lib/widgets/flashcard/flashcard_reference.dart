import 'dart:ui';

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/services/text_service.dart';

import '../../services/verse_service.dart';
import '../../theme.dart';
import 'flashcard.dart';

class FlashcardReference extends FlashcardLayout {
  const FlashcardReference({
    Key? key,
    required run,
    onTap,
  }) : super(key: key, run: run, onTap: onTap);

  @override
  final gradientBegin = Alignment.topRight;
  @override
  final gradientEnd = Alignment.bottomLeft;

  @override
  Widget content(BuildContext ctx) {
    final textDirection = inject.get<CurrentAccount>().langRefDirection;
    return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Stack(alignment: AlignmentDirectional.topCenter, children: [
          Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (run.verse.source != null) ...[
                  Text(run.verse.source!,
                      style: AppTheme.dark.textTheme.titleMedium!.copyWith(
                          color: AppTheme.dark.textTheme.titleMedium!.color!
                              .withOpacity(0.64),
                          fontSize: 20.0,
                          fontWeight: FontWeight.w500,
                          shadows: textShadows())),
                  SizedBox.fromSize(size: const Size.fromHeight(8.0))
                ],
                Text(VerseService().title(run.verse),
                    textDirection: textDirection,
                    style: AppTheme.dark.textTheme.titleLarge!.copyWith(
                        fontSize: 24.0,
                        fontWeight: FontWeight.w600,
                        shadows: textShadows())),
                SizedBox.fromSize(size: const Size.fromHeight(8.0)),
                Text(
                    run.hinting
                        ? TextService().beginning(run.verse.passage)
                        : VerseService().subtitle(run.verse),
                    textDirection: textDirection,
                    style: AppTheme.dark.textTheme.titleMedium!.copyWith(
                        fontSize: 20.0,
                        fontWeight: FontWeight.w600,
                        shadows: textShadows()))
              ]),
          if (!run.inverse) Positioned(bottom: 0, child: VoiceRecorder())
        ]));
  }

  @override
  List<Widget> backgroundLayers() {
    final layers = <Widget>[];
    if (run.verse.level < 0) {
      layers.add(defaultBackground());
    } else {
      layers.add(levelBackground());
    }
    if (run.verse.image != null) {
      layers.add(imageBackground());
    }
    return layers;
  }
}
