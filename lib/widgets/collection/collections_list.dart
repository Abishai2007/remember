import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/collections/collections.dart';

import 'collection.dart';


class CollectionsList extends StatefulWidget {
  @override
  _CollectionsListState createState() => _CollectionsListState();
}

class _CollectionsListState extends State<CollectionsList> {
  final _scrollController = ScrollController();
  late CollectionsBloc _collectionsBloc;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _collectionsBloc = context.read<CollectionsBloc>();
    _collectionsBloc.stream.listen((state) {  // todo: make this work
      if(_scrollController.hasClients && state.fetchStatus == FetchStatus.INITIAL) _scrollController.jumpTo(0.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CollectionsBloc, CollectionsState>(
      builder: (context, state) {
        switch (state.fetchStatus) {
          case FetchStatus.FAILURE:
            return const Center(child: Text('failed to fetch collections'));
          case FetchStatus.SUCCESS:
            if (state.collections.isEmpty) {
              return const Center(child: Text('no collections'));
            }
            return ListView.builder(
              itemBuilder: (BuildContext context, int index) {
                return index >= state.collections.length
                    ? BottomLoader()
                    : CollectionTile(state.collections[index]);
              },
              itemCount: state.hasReachedMax
                  ? state.collections.length
                  : state.collections.length + 1,
              controller: _scrollController,
            );
          default:
            return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) _collectionsBloc.add(CollectionsFetched());
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }
}
