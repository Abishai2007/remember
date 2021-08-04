import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/study/study.dart';
import 'package:remem_me/models/study/study.dart';

import 'framer.dart';

class TextPane extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _TextPaneState();
  }
}

class _TextPaneState extends State<TextPane> {
  final ScrollController _scrollController = ScrollController();
  StudyState lastState;

  @override
  void didUpdateWidget(Widget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (lastState != null && [LineUp, Puzzle, Typing].contains(lastState.runtimeType)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<StudyBloc, StudyState>(
        builder: (BuildContext ctx, StudyState state) {
      lastState = state;
      final framer = Framer(ctx, state);
      var wraps = <Widget>[];
      if (state != null) {
        for (var i = 0; i < state.lines.length && i <= state.pos.line; i++) {
          var items = <Widget>[];
          for (var j = 0;
              i < state.pos.line && j < state.lines[i].length ||
                  i == state.pos.line && j <= state.pos.word;
              j++) {
            items.add(framer.format(Pos(i, j)));
          }
          wraps.add(Wrap(
            spacing: 8.0, // gap between adjacent chips
            runSpacing: 2.0, // gap between lines
            children: items,
          ));
        }
      }

      return Scrollbar(
          child: SingleChildScrollView(
              key: const PageStorageKey<String>('study_scroller'),
              controller: _scrollController,
              child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: DefaultTextStyle(
                      style: framer.stylePlain(),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: wraps)))));
    });
  }
}
