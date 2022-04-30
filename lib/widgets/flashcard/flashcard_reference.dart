import 'dart:ui';

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/services/text_service.dart';

import '../../theme.dart';
import 'flashcard.dart';

class FlashcardReference extends FlashcardLayout {
  const FlashcardReference({
    Key? key,
    required run,
    onTap,
  }) : super(key: key, run: run, onTap: onTap);

  final gradientBegin = Alignment.topRight;
  final gradientEnd = Alignment.bottomLeft;

  String _title(Verse verse) {
    return inject.get<CurrentAccount>().topicPreferred
        ? verse.topic ?? ''
        : verse.reference;
  }

  String _subtitle(Verse verse) {
    return inject.get<CurrentAccount>().topicPreferred
        ? verse.reference
        : verse.topic ?? '';
  }

  @override
  Widget content(BuildContext ctx) {
    return Padding(
        padding: EdgeInsets.all(16.0),
        child: Stack(alignment: AlignmentDirectional.topCenter, children: [
          Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(_title(run.verse),
                    style: AppTheme.dark.textTheme.headline6!.copyWith(
                        fontSize: 24.0,
                        fontWeight: FontWeight.w600,
                        shadows: textShadows())),
                SizedBox.fromSize(size: Size.fromHeight(8.0)),
                Text(
                    run.hinting
                        ? TextService().beginning(run.verse.passage)
                        : _subtitle(run.verse),
                    style: AppTheme.dark.textTheme.subtitle1!.copyWith(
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
