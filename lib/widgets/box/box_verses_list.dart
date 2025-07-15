import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';

import '../../blocs/blocs.dart';
import '../widgets.dart';

class BoxVersesList extends StatefulWidget {
  final List<Verse> verses;

  const BoxVersesList({super.key, required this.verses});

  @override
  State<BoxVersesList> createState() => _BoxVersesListState();
}

class _BoxVersesListState extends State<BoxVersesList> {
  final _scrollController = ScrollController();

  @override
  Widget build(BuildContext ctx) {
    return Scrollbar(
        controller: _scrollController,
        thumbVisibility: false,
        interactive: true,
        thickness: 8,
        radius: const Radius.circular(4),
        child: StreamBuilder<LocalDate>(
            stream: I<ScoresBloc>().goalReachedStream,
            // todo: listen to date change (like FilteredVersesBloc._mapAppResumedToState)
            builder: (ctx, snapshot) {
              return ValueListenableBuilder<Box>(
                  valueListenable:
                      I<Settings>().listenable(keys: Settings.VERSES_LIST_TIPS),
                  builder: (context, bx, wdg) {
                    final tips = VersesTipsProvider.getBoxTips(ctx, widget.verses, snapshot.data);
                    return SafeArea(
                      bottom: false,
                      child: BaseVersesList(
                        verses: widget.verses,
                        tips: tips,
                        scrollController: _scrollController,
                        verseBuilder: (context, verse, height) => SelectableVerseTile(verse, height: height),
                      ),
                    );
                  });
            }));
  }

}
