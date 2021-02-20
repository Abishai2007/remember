import 'package:collections/collections.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/widgets/collection/collection.dart';
import 'package:remem_me/widgets/search/search.dart';
import 'package:remem_me/widgets/widgets.dart';

class CollectionsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
      appBar: _appBar(ctx),
      body: BlocProvider<CollectionsBloc>.value(
        value: BlocProvider.of<OrderedVersesNewBloc>(ctx),
        child: FilteredVerses(),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  PreferredSizeWidget _appBar(BuildContext ctx) {
    return StackedBar(
      base: _titleBar(ctx),
      overlay: SizedBox.shrink(),
    );
  }

  PreferredSizeWidget _titleBar(BuildContext ctx) {
    return AppBar(
      title: CollectionsTitle(),
      actions: [
        IconButton(
          icon: Icon(Icons.search_rounded),
          onPressed: () {},
        )
      ],
    );
  }
}
