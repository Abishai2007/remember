import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:remem_me/utils/color.dart';

import '../../theme.dart';

abstract class FlashcardLayout extends StatelessWidget {
  const FlashcardLayout({
    Key key,
    @required this.run,
    this.onTap,
  }) : super(key: key);

  final FlashcardRun run;
  final Function onTap;

  Alignment get gradientBegin;

  Alignment get gradientEnd;

  Widget content(BuildContext ctx);

  @override
  Widget build(BuildContext ctx) {
    final layers = backgroundLayers();
    layers.add(Material(
      color: Colors.transparent,
      child: InkWell(
        splashColor: Colors.white.withOpacity(0.1),
        highlightColor: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: content(ctx),
      ),
    ));
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxWidth: 700),
      child: Card(
        elevation: 4,
        clipBehavior: Clip.hardEdge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Stack(children: layers),
      ),
    );
  }

  List<Widget> backgroundLayers() {
    final layers = <Widget>[];
    if (run.verse.level < 0) {
      layers.add(defaultBackground());
    } else {
      layers.add(levelBackground());
    }
    return layers;
  }

  Container levelBackground() {
    return Container(
      color: run.verse.color ?? Flat.grey,
      margin: EdgeInsets.all(1.0),
    );
  }

  Widget blurredImageBackground() {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(
        sigmaX: 2.0,
        sigmaY: 2.0,
      ),
      child: imageBackground(),
    );
  }

  Container imageBackground() {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
            fit: BoxFit.cover,
            image: CachedNetworkImageProvider(
              run.verse.image,
            )),
      ),
    );
  }

  Container defaultBackground() {
    return Container(
        decoration: BoxDecoration(
            gradient: LinearGradient(
      colors: [Color(0xFFB30000), Color(0xFFDD1133), Color(0xFF880033)],
      begin: gradientBegin,
      end: gradientEnd,
    )));
  }

  Container gradientLayer() {
    return Container(
        decoration: BoxDecoration(
            gradient: LinearGradient(
      colors: [Color(0x44331100), Color(0x22001122), Color(0x44000022)],
      begin: gradientBegin,
      end: gradientEnd,
    )));
  }

  List<Shadow> textShadows() {
    return run.verse.image != null
        ? [
            Shadow(
              blurRadius: 6.0,
              color: Colors.black,
              offset: Offset(1.0, 2.0),
            ),
          ]
        : [];
  }
}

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
                    ),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(_text(run),
                              style: Theme.of(ctx)
                                  .textTheme
                                  .subtitle1
                                  .copyWith(shadows: textShadows()))
                        ])))));
  }

  @override
  List<Widget> backgroundLayers() {
    final layers = super.backgroundLayers();
    if (run.verse.image != null) {
      layers.add(blurredImageBackground());
    }
    if (run.verse.level >= 0 || run.verse.image != null) {
      layers.add(gradientLayer());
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

class FlashcardReference extends FlashcardLayout {
  const FlashcardReference({
    Key key,
    @required run,
    onTap,
  }) : super(key: key, run: run, onTap: onTap);

  final gradientBegin = Alignment.topRight;
  final gradientEnd = Alignment.bottomLeft;

  @override
  Widget content(BuildContext ctx) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(run.verse.reference,
            style: Theme.of(ctx)
                .textTheme
                .headline6
                .copyWith(shadows: textShadows())),
        SizedBox.fromSize(size: Size.fromHeight(4.0)),
        Text(run.verse.topic,
            style: Theme.of(ctx)
                .textTheme
                .subtitle1
                .copyWith(shadows: textShadows())),
      ],
    );
  }

  @override
  List<Widget> backgroundLayers() {
    final layers = super.backgroundLayers();
    if (run.verse.image != null) {
      layers.add(imageBackground());
    }
    if (run.verse.level >= 0 && run.verse.image == null) {
      layers.add(gradientLayer());
    }
    return layers;
  }
}
