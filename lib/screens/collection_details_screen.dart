import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/collection_verses_bloc/collection_verses.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:repository_core/repository_core.dart';

typedef OnImportCallback = Function(List<VerseEntity> verses);

class CollectionDetailsScreen extends StatelessWidget {
  final Collection collection;
  final OnImportCallback onImport;

  const CollectionDetailsScreen(this.collection,
      {Key key, @required this.onImport})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
            title: Text(collection.name)),
        body: BlocBuilder<CollectionVersesBloc, CollectionVersesState>(
            builder: (BuildContext ctx, CollectionVersesState state) {
              return state.status == FetchStatus.SUCCESS
                  ? Text(state.verses.length.toString())
                  : Text('nothing');
            }));
  }
}
