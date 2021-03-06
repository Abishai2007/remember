import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/collection_details_bloc/collection_details.dart';

class CollectionDetailsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CollectionDetailsBloc, CollectionDetailsState>(
        builder: (BuildContext ctx, CollectionDetailsState state) {
      return Scaffold(
          appBar: AppBar(
              title:
                  Text(state.collection != null ? state.collection.name : '')));
    });
  }
}
