
import 'package:flutter/material.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/services/verse_service.dart';

import '../../theme.dart';
import 'flashcard.dart';

class FlashcardPassage extends FlashcardLayout {
  const FlashcardPassage({
    Key key,
    @required run,
    onTap,
  }) : super(key: key, run: run, onTap: onTap);

  final gradientBegin = Alignment.topLeft;
  final gradientEnd = Alignment.bottomRight;

  @override
  Widget content(BuildContext ctx) {
    return LayoutBuilder(
        builder: (BuildContext context, BoxConstraints viewport) => Scrollbar(
            child: SingleChildScrollView(
                child: Container(
                    padding: EdgeInsets.all(16.0),
                    constraints: BoxConstraints(
                      minHeight: viewport.maxHeight,
                      minWidth: double.infinity,
                    ),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(_text(run),
                              style: AppTheme.dark.textTheme.subtitle2.copyWith(height: 1.25),
                          )
                        ])))));
  }

  @override
  List<Widget> backgroundLayers() {
    final layers = <Widget>[];
    if(run.verse.level < 0) {
      layers.add(defaultBackground());
    } else {
      layers.add(levelBackground());
    }
    if (run.verse.image != null) {
      layers.add(blurredImageBackground());
    }
    return layers;
  }

  _text(FlashcardRun run) {
    final lines = VerseService().lines(run.verse);
    if (run.revealLines == 0 || run.revealLines == lines.length) {
      return run.verse.passage;
    } else {
      return lines.getRange(0, run.revealLines).join('\n') + '\n...';
    }
  }
}
