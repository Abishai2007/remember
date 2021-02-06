import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/blocs/verses/verses.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/screens/screens.dart';
import 'package:remem_me/widget_keys.dart';
import 'package:time_machine/time_machine.dart';

import '../l10n.dart';

class DetailsScreen extends StatelessWidget {
  final int id;

  DetailsScreen({Key key, @required this.id})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VersesBloc, EntitiesState<Verse>>(
      builder: (context, state) {
        final verse = (state as EntitiesLoadSuccess<Verse>)
            .entities
            .firstWhere((verse) => verse.id == id, orElse: () => null);
        return Scaffold(
          appBar: AppBar(
            title: Text(L10ns.of(context).t8('description')),
            actions: [
              IconButton(
                tooltip: L10ns.of(context).t8('delete'),
                icon: Icon(Icons.delete_rounded),
                onPressed: () {
                  //BlocProvider.of<VersesBloc>(context).add(EntitiesDeleted([verse]));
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
                                value: verse.due != null,
                                onChanged: (_) {
                                  BlocProvider.of<VersesBloc>(context).add(
                                    EntityUpdated(
                                      verse.copyWith(review: LocalDate.today()),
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
                                      style:
                                          Theme.of(context).textTheme.headline5,
                                    ),
                                  ),
                                ),
                                Text(
                                  verse.passage,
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
            tooltip: L10ns.of(context).t8('edit_verse'),
            child: Icon(Icons.edit_rounded),
            onPressed: verse == null
                ? null
                : () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) {
                          return EditVerseScreen(
                            onSave: (updatedVerse) {
                              BlocProvider.of<VersesBloc>(context).add(
                                EntityUpdated(updatedVerse),
                              );
                            },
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
