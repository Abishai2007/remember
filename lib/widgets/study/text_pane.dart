import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/study/study.dart';
import 'package:remem_me/models/study/study.dart';
import 'package:remem_me/services/study_service.dart';
import 'package:remem_me/utils/color.dart';

typedef FormatCallback = Widget Function(BuildContext, String);

class TextPane extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<StudyBloc, StudyState>(
        builder: (BuildContext ctx, StudyState state) {
      var wraps = <Widget>[];
      if (state != null) {
        for (var i = 0; i < state.lines.length && i <= state.pos.line; i++) {
          var items = <Widget>[];
          for (var j = 0;
              i < state.pos.line && j < state.lines[i].length ||
                  i == state.pos.line && j <= state.pos.word;
              j++) {
            items.add(_format(ctx, state, Pos(i, j)));
          }
          wraps.add(Wrap(
            spacing: 8.0, // gap between adjacent chips
            runSpacing: 2.0, // gap between lines
            children: items,
          ));
        }
      }

      return SingleChildScrollView(
          child: Padding(
              padding: EdgeInsets.all(16.0),
              child: DefaultTextStyle(
                  style: _stylePlain(ctx),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: wraps))));
    });
  }

  Widget _format(BuildContext ctx, StudyState state, Pos pos) {
    if (state is Obfuscation && state.revealed[pos.line][pos.word]) {
      return _blurShow(ctx, state.lines[pos.line][pos.word]);
    } else if (state is Obfuscation && state.obfuscated[pos.line][pos.word]) {
      return _blur(ctx, state, pos);
    } else if ((state is LineUp) &&
        (pos.line > state.revealed.line ||
            pos.line == state.revealed.line &&
                pos.word > state.revealed.word)) {
      return _formatHint(ctx, state, state.lines[pos.line][pos.word]);
    } else {
      return _strip(ctx, state.lines[pos.line][pos.word], _plain);
    }
  }

  Widget _plain(BuildContext ctx, String word) {
    return Text(word);
  }

  Widget _blur(BuildContext ctx, Obfuscation state, Pos pos) {
    return InkWell(
        child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 4.0, sigmaY: 4.0),
            child: Text(state.lines[pos.line][pos.word])),
        onTap: () => BlocProvider.of<StudyBloc>(ctx).add(Revealed(pos)));
  }

  Widget _blurShow(BuildContext ctx, String word) {
    return Text(word, style: TextStyle(shadows: _shadows(ctx)));
  }

  Widget _underline(BuildContext ctx, String word) {
    return Stack(children: [
      _lineFill(ctx),
      Text(word, style: _styleTransparent(ctx)),
    ]);
  }

  Widget _lineShow(BuildContext ctx, String word) {
    return Stack(children: [
      _lineFill(ctx),
      Text(word),
    ]);
  }

  Widget _initial(BuildContext ctx, String word) {
    return _lineShow(ctx, word.substring(0, 1));
  }

  Widget _initialUnderline(BuildContext ctx, String word) {
    return Stack(children: [
      _lineFill(ctx),
      Text(word, style: _styleTransparent(ctx)),
      Text(word.substring(0, 1)),
    ]);
  }

  Widget _formatHint(BuildContext ctx, StudyState state, String word) {
    if (state is LineUp) {
      final p = state.hasPlaceholders, i = state.hasInitials;
      if (p && i) return _strip(ctx, word, _initialUnderline);
      if (p && !i) return _strip(ctx, word, _underline);
      if (!p && i) return _strip(ctx, word, _initial);
    }
    return SizedBox.shrink();
  }

  _strip(BuildContext ctx, String word, FormatCallback format) {
    final before = StudyService().punctuationBefore(word);
    final after = StudyService().punctuationAfter(word);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      if (before > 0) Text(word.substring(0, before)),
      format(ctx, word.substring(before, word.length - after)),
      if (after > 0) Text(word.substring(word.length - after, word.length)),
    ]);
  }

  Widget _lineFill(BuildContext ctx) {
    return Positioned.fill(
        child: Container(
      decoration: BoxDecoration(
          border: Border(
              bottom: BorderSide(
                  color: Theme.of(ctx).colorScheme.secondary.withOpacity(0.32),
                  width: 7.0))),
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

  @Deprecated('use blur() instead')
  Widget _blurDeprecated(BuildContext ctx, StudyState state, Pos pos) {
    return InkWell(
      child: Text(state.lines[pos.line][pos.word],
          style: TextStyle(color: Colors.transparent, shadows: _shadows(ctx))),
      onTap: () => BlocProvider.of<StudyBloc>(ctx).add(Revealed(pos)),
    );
  }

  @Deprecated('use underline() instead')
  Widget lineDeprecated(BuildContext ctx, String word) {
    return Text(word, style: _styleUnderlineTransparent(ctx));
  }

  @Deprecated('use lineShow() instead')
  Widget lineShowDeprecated(BuildContext ctx, String word) {
    return Stack(children: [
      Text(word, style: _styleUnderlineTransparent(ctx)),
      Text(word)
    ]);
  }

  @Deprecated('use initialUnderline() instead')
  Widget initialLineDeprecated(BuildContext ctx, String word) {
    return Stack(children: [
      Text(word, style: _styleUnderlineTransparent(ctx)),
      Text(word.substring(0, 1))
    ]);
  }
}
