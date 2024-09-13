import 'package:flutter/material.dart';
import 'package:remem_me/models/models.dart';

import '../widgets.dart';

class VersesList extends StatefulWidget {
  final List<Verse> verses;
  final Widget Function(Verse verse) createTile;
  final List<Tip> tips;

  const VersesList(
      {super.key,
      required this.verses,
      required this.createTile,
      this.tips = const []});

  @override
  State<VersesList> createState() => _VersesListState();
}

class _VersesListState extends State<VersesList> {
  final _scrollController = ScrollController();

  @override
  Widget build(BuildContext ctx) {
    return Scrollbar(
        controller: _scrollController,
        interactive: true,
        thickness: 8,
        radius: const Radius.circular(4),
        child: ListView.builder(
          shrinkWrap: true,
          //padding: const EdgeInsets.only(top: 0, bottom: 0),
          controller: _scrollController,
          itemCount: widget.verses.length + widget.tips.length,
          // prototypeItem: widget.createTile(widget.verses.first),  // todo: create a verse with a tag as prototype
          itemBuilder: (BuildContext context, int index) {
            return index < widget.tips.length
                ? _createTip(index)
                : _createVerse(index - widget.tips.length);
          },
        ));
  }

  Widget _createTip(int i) {
    return TipTile(widget.tips[i]);
  }

  Widget _createVerse(int i) {
    return widget.createTile(widget.verses[i]);
  }
}
