import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/widgets/box/box.dart';
import 'package:repository/repository.dart';

class VersesList extends StatefulWidget {
  final List<Verse> verses;
  final Widget Function(Verse verse) createTile;

  const VersesList({super.key, required this.verses, required this.createTile});

  @override
  State<VersesList> createState() => _VersesListState();
}

class _VersesListState extends State<VersesList> {
  final _scrollController = ScrollController();
  bool _isTipOn = di<Settings>().getBool(Settings.TIP_VERSE_ON) ?? true;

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
          itemCount: widget.verses.length + (_isTipOn ? 1 : 0),
          // prototypeItem: widget.createTile(widget.verses.first),  // todo: create a verse with a tag as prototype
          itemBuilder: (BuildContext context, int index) {
            if (_isTipOn && index == 0) return const TipTile();   // RETURN
            final verse = widget.verses[index - (_isTipOn ? 1 : 0)];
            return widget.createTile(verse);
          },
        ));
  }
}
