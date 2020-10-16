import 'package:flutter/material.dart';
import 'package:repository_core/repository_core.dart';

abstract class FlashcardLayout extends StatelessWidget {
  const FlashcardLayout({
    Key key,
    @required this.verse,
    this.onTap,
  }) : super(key: key);

  final Verse verse;
  final Function onTap;
  Alignment get gradientBegin;
  Alignment get gradientEnd;
  Widget content(BuildContext ctx);

  @override
  Widget build(BuildContext ctx) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxWidth: 700),
      child: Card(
        elevation: 4,
        clipBehavior: Clip.hardEdge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [Color(0xFFB30000), Color(0xFFDD1133), Color(0xFF880033)],
              begin: gradientBegin,
              end: gradientEnd,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              splashColor: Colors.white.withOpacity(0.1),
              highlightColor: Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              onTap: onTap,
              child: content(ctx),
            ),
          ),
        ),
      ),
    );
  }
}


class FlashcardPassage extends FlashcardLayout {
  const FlashcardPassage({
    Key key,
    @required verse,
    onTap,
  }) : super(key: key, verse: verse, onTap: onTap);

  final gradientBegin = Alignment.topLeft;
  final gradientEnd = Alignment.bottomRight;

  Widget content(BuildContext ctx) {
    return LayoutBuilder(
        builder: (BuildContext context, BoxConstraints viewport) => Scrollbar(
            child: SingleChildScrollView(
                child: Container(
                    padding: EdgeInsets.all(16.0),
                    constraints: BoxConstraints(
                      minHeight: viewport.maxHeight,
                    ),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(verse.passage,
                              style: Theme.of(ctx).textTheme.body1)
                        ])))));
  }
}


class FlashcardReference extends FlashcardLayout {
  const FlashcardReference({
    Key key,
    @required verse,
    onTap,
  }) : super(key: key, verse: verse, onTap: onTap);

  final gradientBegin = Alignment.topRight;
  final gradientEnd = Alignment.bottomLeft;

  Widget content(BuildContext ctx) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(verse.reference, style: Theme.of(ctx).textTheme.headline),
        // Text(verse.topic, style: Theme.of(ctx).textTheme.body1),
      ],
    );
  }
}
