import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/study/study.dart';
import 'package:remem_me/models/study/study.dart';
import 'package:remem_me/utils/color.dart';

class TextPane extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<StudyBloc, StudyState>(
        builder: (BuildContext ctx, StudyState state) {
      var wraps = <Widget>[];
      if (state != null) {
        for (var i = 0;
            i < state.lines.length &&
                (state.pos == null || i <= state.pos.line);
            i++) {
          var items = <Widget>[];
          for (var j = 0;
              j < state.lines[i].length &&
                  (state.pos == null ||
                      i <= state.pos.line ||
                      j <= state.pos.word);
              j++) {
            items.add(format(ctx, state, Pos(i, j)));
          }
          wraps.add(Wrap(
            spacing: 8.0, // gap between adjacent chips
            runSpacing: 2.0, // gap between lines
            children: items,
          ));
        }
      }

      return Padding(
          padding: EdgeInsets.all(16.0),
          child: DefaultTextStyle(
              style: _stylePlain(ctx),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: wraps)));
    });
  }

  Widget format(BuildContext ctx, StudyState state, Pos pos) {
    if (state is Obfuscation && state.revealed[pos.line][pos.word]) {
      return blurShow(ctx, state.lines[pos.line][pos.word]);
    } else if (state is Obfuscation && state.obfuscated[pos.line][pos.word]) {
      return blur(ctx, state, pos);
    } else if (state is LineUp &&
        (pos.line > state.revealed.line ||
            pos.line == state.revealed.line &&
                pos.word > state.revealed.word)) {
      return initialUnderline(ctx, state.lines[pos.line][pos.word] + '(${pos.line},${pos.word})');
    } else {
      return plain(ctx, state.lines[pos.line][pos.word] + '(${pos.line},${pos.word})');
    }
  }

  Widget plain(BuildContext ctx, String word) {
    return Text(word);
  }

  Widget blurDeprecated(BuildContext ctx, String word) {
    return ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 4.0, sigmaY: 4.0),
        child: Text(word));
  }

  Widget blur(BuildContext ctx, StudyState state, Pos pos) {
    return InkWell(
      child: Text(state.lines[pos.line][pos.word],
          style: TextStyle(color: Colors.transparent, shadows: _shadows(ctx))),
      onTap: () => BlocProvider.of<StudyBloc>(ctx).add(Revealed(pos)),
    );
  }

  Widget blurShow(BuildContext ctx, String word) {
    return Text(word, style: TextStyle(shadows: _shadows(ctx)));
  }

  Widget lineDeprecated(BuildContext ctx, String word) {
    return Text(word, style: _styleUnderlineTransparent(ctx));
  }

  Widget underline(BuildContext ctx, String word) {
    return Stack(children: [
      _lineFill(ctx),
      Text(word, style: _styleTransparent(ctx)),
    ]);
  }

  Widget lineShowDeprecated(BuildContext ctx, String word) {
    return Stack(children: [
      Text(word, style: _styleUnderlineTransparent(ctx)),
      Text(word)
    ]);
  }

  Widget lineShow(BuildContext ctx, String word) {
    return Stack(children: [
      _lineFill(ctx),
      Text(word),
    ]);
  }

  Widget initial(BuildContext ctx, String word) {
    return lineShow(ctx, word.substring(0, 1));
  }

  Widget initialLineDeprecated(BuildContext ctx, String word) {
    return Stack(children: [
      Text(word, style: _styleUnderlineTransparent(ctx)),
      Text(word.substring(0, 1))
    ]);
  }

  Widget initialUnderline(BuildContext ctx, String word) {
    return Stack(children: [
      _lineFill(ctx),
      Text(word, style: _styleTransparent(ctx)),
      Text(word.substring(0, 1))
    ]);
  }

  Widget _lineFill(BuildContext ctx) {
    return Positioned.fill(
        child: Container(
      decoration: BoxDecoration(
          border: Border(
              bottom: BorderSide(
                  color: Theme.of(ctx).colorScheme.secondary, width: 7.0))),
    ));
  }

  TextStyle _stylePlain(BuildContext ctx) {
    return Theme.of(ctx).textTheme.subtitle2;
  }

  TextStyle _styleTransparent(BuildContext ctx) {
    return Theme.of(ctx)
        .textTheme
        .subtitle2
        .copyWith(color: Colors.transparent);
  }

  TextStyle _styleUnderline(BuildContext ctx) {
    return TextStyle(
      decoration: TextDecoration.underline,
      decorationThickness: 8.0,
      decorationColor: Flat.amber,
    );
  }

  TextStyle _styleUnderlineTransparent(BuildContext ctx) {
    return _styleUnderline(ctx).copyWith(color: Colors.transparent);
  }

  List<Shadow> _shadows(BuildContext ctx) {
    return [
      Shadow(
        blurRadius: 10.0,
        color: Theme.of(ctx).textTheme.subtitle2.color,
      )
    ];
  }
}
