import 'package:flutter/material.dart';
import 'package:remem_me/models/models.dart';

class VersesList extends StatefulWidget {
  final List<Verse> verses;
  final Widget Function(Verse verse) createTile;

  const VersesList({super.key, required this.verses, required this.createTile});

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
          padding: const EdgeInsets.only(top: 4, bottom: 80),
          controller: _scrollController,
          itemCount: widget.verses.length,
          // prototypeItem: widget.createTile(widget.verses.first),  // todo: create a verse with a tag as prototype
          itemBuilder: (BuildContext context, int index) {
            final verse = widget.verses[index];
            return widget.createTile(verse);
          },
        ));
  }
}
