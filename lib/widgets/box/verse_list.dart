import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/screens/screens.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:repository_core/repository_core.dart';
import 'package:time_machine/time_machine.dart';
import 'package:verses_app_core/verses_app_core.dart';


import '../../l10n.dart';


class VersesList<T extends OrderedVersesBloc> extends StatelessWidget {
  const VersesList({
    Key key,
    @required this.verses,
  }) : super(key: key);

  final List<Verse> verses;

  @override
  Widget build(BuildContext ctx) {
    return ListView.builder(
      key: ArchSampleKeys.verseList,
      itemCount: verses.length,
      itemBuilder: (BuildContext context, int index) {
        final verse = verses[index];
        return VerseTile<T>(
          verse: verse,
          index: index,
          /*onDismissed: (direction) {
            BlocProvider.of<VersesBloc>(context).add(VerseDeleted(verse));
            Scaffold.of(context).showSnackBar(DeleteVerseSnackBar(
              key: ArchSampleKeys.snackbar,
              verse: verse,
              onUndo: () => BlocProvider.of<VersesBloc>(context)
                  .add(VerseAdded(verse)),
              localizations: L10ns.of(context),
            ));
          },*/
          /*onTap: () async {
            final removedVerse = await Navigator.of(context).push(
              MaterialPageRoute(builder: (_) {
                return DetailsScreen(id: verse.id);
              }),
            );
            if (removedVerse != null) {
              Scaffold.of(context).showSnackBar(DeleteVerseSnackBar(
                key: ArchSampleKeys.snackbar,
                verse: verse,
                onUndo: () => BlocProvider.of<VersesBloc>(context)
                    .add(VerseAdded(verse)),
                localizations: L10ns.of(context),
              ));
            }
          },*/
          /*onCheckboxChanged: (_) {
            BlocProvider.of<VersesBloc>(context).add(
              VerseUpdated(verse.copyWith(review: LocalDate.today())),
            );
          },*/
        );
      },
    );
  }
}
