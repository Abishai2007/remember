import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_core/app_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';

import '../widgets.dart';
import 'collection.dart';

class CollectionsList extends StatefulWidget {
  const CollectionsList({super.key});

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
    _collectionsBloc.stream.listen((state) {
      if (_scrollController.hasClients && state.fetchStatus == Status.none) {
        _scrollController.jumpTo(0.0);
      }
    });
  }

  @override
  Widget build(BuildContext ctx) {
    return Container(
        color: Theme.of(ctx).colorScheme.surfaceContainerHigh,
        child: BlocBuilder<CollectionsBloc, CollectionsState>(
            builder: (context, state) {
          if (state.collections.isEmpty) {
            return Center(
                child: state.fetchStatus == Status.broken
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(L10n.of(ctx).t8('Collections.fetch.error')),
                          const SizedBox(height: 16),
                          IconButton(
                            onPressed: () => _collectionsBloc
                                .add(CollectionsInitiated(state.query)),
                            icon: const Icon(Icons.refresh),
                          ),
                        ],
                      )
                    : state.fetchStatus == Status.done
                        ? Text(L10n.of(ctx).t8('Collections.empty'))
                        : const CircularProgressIndicator());
          } else {
            return GridView.builder(
              padding:
                  const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 640,
                  childAspectRatio: 7 / 8,
                  crossAxisSpacing: 4.0,
                  mainAxisSpacing: 4.0),
              itemBuilder: (BuildContext context, int index) {
                return index >= state.collections.length
                    ? state.fetchStatus == Status.broken
                        ? Center(
                            child: Text(
                                L10n.of(ctx).t8('Collections.fetch.error')))
                        : const BottomLoader()
                    : CollectionTile(state.collections[index]);
              },
              itemCount: state.hasReachedMax
                  ? state.collections.length
                  : state.collections.length + 1,
              controller: _scrollController,
            );
          }
        }));
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_collectionsBloc.state.fetchStatus != Status.active && _isBottom) {
      _collectionsBloc.add(CollectionsFetched());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }
}
