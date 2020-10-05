import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:verses_app_core/verses_app_core.dart';
import 'package:remem_me/blocs/verses/verses.dart';
import 'package:remem_me/screens/screens.dart';
import 'package:remem_me/remem_me_keys.dart';

class DetailsScreen extends StatelessWidget {
  final int id;

  DetailsScreen({Key key, @required this.id})
      : super(key: key ?? ArchSampleKeys.verseDetailsScreen);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VersesBloc, VersesState>(
      builder: (context, state) {
        final verse = (state as VersesLoadSuccess)
            .verses
            .firstWhere((verse) => verse.id == id, orElse: () => null);
        final localizations = ArchSampleLocalizations.of(context);
        return Scaffold(
          appBar: AppBar(
            title: Text(localizations.verseDetails),
            actions: [
              IconButton(
                tooltip: localizations.deleteVerse,
                key: ArchSampleKeys.deleteVerseButton,
                icon: Icon(Icons.delete),
                onPressed: () {
                  BlocProvider.of<VersesBloc>(context).add(VerseDeleted(verse));
                  Navigator.pop(context, verse);
                },
              )
            ],
          ),
          body: verse == null
              ? Container(key: FlutterVersesKeys.emptyDetailsContainer)
              : Padding(
                  padding: EdgeInsets.all(16.0),
                  child: ListView(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(right: 8.0),
                            child: Checkbox(
                                key: FlutterVersesKeys.detailsScreenCheckBox,
                                value: verse.due,
                                onChanged: (_) {
                                  BlocProvider.of<VersesBloc>(context).add(
                                    VerseUpdated(
                                      verse.copyWith(due: !verse.due),
                                    ),
                                  );
                                }),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Hero(
                                  tag: '${verse.id}__heroTag',
                                  child: Container(
                                    width: MediaQuery.of(context).size.width,
                                    padding: EdgeInsets.only(
                                      top: 8.0,
                                      bottom: 16.0,
                                    ),
                                    child: Text(
                                      verse.reference,
                                      key: ArchSampleKeys.detailsVerseItemReference,
                                      style:
                                          Theme.of(context).textTheme.headline5,
                                    ),
                                  ),
                                ),
                                Text(
                                  verse.passage,
                                  key: ArchSampleKeys.detailsVerseItemPassage,
                                  style: Theme.of(context).textTheme.subtitle1,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
          floatingActionButton: FloatingActionButton(
            key: ArchSampleKeys.editVerseFab,
            tooltip: localizations.editVerse,
            child: Icon(Icons.edit),
            onPressed: verse == null
                ? null
                : () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) {
                          return AddEditScreen(
                            key: ArchSampleKeys.editVerseScreen,
                            onSave: (reference, passage) {
                              BlocProvider.of<VersesBloc>(context).add(
                                VerseUpdated(
                                  verse.copyWith(reference: reference, passage: passage),
                                ),
                              );
                            },
                            isEditing: true,
                            verse: verse,
                          );
                        },
                      ),
                    );
                  },
          ),
        );
      },
    );
  }
}
