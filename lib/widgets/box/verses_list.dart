import 'package:flutter/material.dart';
import 'package:remem_me/models/models.dart';

class VersesList extends StatelessWidget {
  final List<Verse> verses;
  final Widget Function(Verse verse) createTile;
  final ScrollController scrollController;

  const VersesList({Key? key, required this.verses, required this.createTile, required this.scrollController})
      : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return Scrollbar(
        controller: scrollController,
        interactive: true,
        thickness: 8,
        radius: const Radius.circular(4),
        child: ListView.builder(
          shrinkWrap: true,
          padding: const EdgeInsets.only(top: 4, bottom: 80),
          controller: scrollController,
          itemCount: verses.length,
          // prototypeItem: widget.createTile(widget.verses.first),  // todo: create a verse with a tag as prototype
          itemBuilder: (BuildContext context, int index) {
            final verse = verses[index];
            return createTile(verse);
          },
        ));
  }
}
