import 'package:app_core/app_core.dart';
import 'package:audio_service/audio_service.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';

import '../../blocs/text_to_speech/tts_handler.dart';
import '../widgets.dart';

class VersesList extends StatefulWidget {
  final List<Verse> verses;
  final Widget Function(Verse verse) createTile;
  final bool hasTip;

  const VersesList(
      {super.key,
      required this.verses,
      required this.createTile,
      this.hasTip = false});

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
        child: ValueListenableBuilder<Box>(
            valueListenable:
                di<Settings>().listenable(keys: [Settings.TIP_VERSE_SELECT_ON]),
            builder: (context, bx, wdg) {
              final bool isTipOn = widget.hasTip &&
                  (di<Settings>().getBool(Settings.TIP_VERSE_SELECT_ON) ??
                      true);
              return ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.only(top: 4, bottom: 80),
                controller: _scrollController,
                itemCount: widget.verses.length + (isTipOn ? 1 : 0),
                // prototypeItem: widget.createTile(widget.verses.first),  // todo: create a verse with a tag as prototype
                itemBuilder: (BuildContext context, int index) {
                  if (isTipOn && index == 0) {
                    return const TipTile(); // RETURN
                  }
                  final verse = widget.verses[index - (isTipOn ? 1 : 0)];
                  return widget.createTile(verse);
                },
              );
            }));
  }
}
