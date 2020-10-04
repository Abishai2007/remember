import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/verse/verse.dart';
import 'package:remem_me/screens/screens.dart';
import 'package:remem_me/widgets/widgets.dart';

import '../localization.dart';

class DetailsScreen extends StatelessWidget {
  final int id;

  DetailsScreen({Key key, @required this.id})
      : super(key: key ?? RememMeKeys.verseDetailsScreen);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VersesBloc, VersesState>(
      builder: (context, state) {
        final verse = (state as VersesLoadSuccess)
            .verses
            .firstWhere((verse) => verse.id == id, orElse: () => null);
        final localizations = RememMeLocalizations.of(context);
        return Scaffold(
          appBar: AppBar(
            title: Text(localizations.verseDetails),
            actions: [
              IconButton(
                tooltip: localizations.deleteVerse,
                key: RememMeKeys.deleteVerseButton,
                icon: Icon(Icons.delete),
                onPressed: () {
                  BlocProvider.of<VersesBloc>(context).add(VerseDeleted(verse));
                  Navigator.pop(context, verse);
                },
              )
            ],
          ),
          body: verse == null
              ? Container(key: RememMeKeys.emptyDetailsContainer)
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
                          key: RememMeKeys.detailsScreenCheckBox,
                          value: verse.selected,
                          onChanged: (_) {
                            BlocProvider.of<VersesBloc>(context).add(
                              VerseUpdated(
                                verse.copyWith(selected: !verse.selected),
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
                                key: RememMeKeys.detailsVerseItemTask,
                                style:
                                Theme.of(context).textTheme.headline5,
                              ),
                            ),
                          ),
                          Text(
                            verse.passage,
                            key: RememMeKeys.detailsVerseItemNote,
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
            key: RememMeKeys.editVerseFab,
            tooltip: localizations.editVerse,
            child: Icon(Icons.edit),
            onPressed: verse == null
                ? null
                : () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) {
                    return AddEditScreen(
                      key: RememMeKeys.editVerseScreen,
                      onSave: (task, note) {
                        BlocProvider.of<VersesBloc>(context).add(
                          VerseUpdated(
                            verse.copyWith(reference: task, passage: note),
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