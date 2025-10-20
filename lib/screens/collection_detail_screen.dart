import 'package:app_core/app_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/widgets/collection/collection.dart';
import 'package:remem_me/widgets/metrics/metrics.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:remem_me/widgets/button/subscribe_button.dart';
import 'package:repository/repository.dart';
import 'package:share_plus/share_plus.dart';

typedef OnImportCallback = Function(List<VerseEntity> verses);

class CollectionDetailScreen extends StatelessWidget {
  const CollectionDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CollectionDetailBloc, CollectionDetailState>(
        builder: (BuildContext ctx, CollectionDetailState state) {
      if (state is CollectionDetailLoadSuccess) {
        return Scaffold(
            appBar: AppBar(
              title: Text(state.collection.name),
              actions: [
                SubscribeButton(
                  deckId: state.collection.id,
                  publisherId: state.collection.publisher.id,
                ),
                if (state.collection.subscriberCount > 0)
                  _btnMetrics(ctx, state),
                _btnShare(ctx, state),
              ],
            ),
            body: Stack(children: [
              Scrollbar(
                  thumbVisibility: false,
                  child: SingleChildScrollView(
                      primary: true,
                      padding: const EdgeInsets.symmetric(
                          vertical: 8.0, horizontal: 4.0),
                      child: SafeArea(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 800),
                            child: Card(
                                clipBehavior: Clip.antiAlias,
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _collectionInfo(ctx, state),
                                      const Divider(thickness: 1.0, height: 0),
                                      if (state.loadingVerses && state.collection.verses.isEmpty)
                                        _loadingIndicator(state)
                                      else
                                        CollectionVersesList(
                                            collection: state.collection),
                                      if (state.loadingVerses && state.collection.verses.isNotEmpty)
                                        _loadingProgressFooter(state),
                                    ])),
                          ),
                        ),
                      ))),
              if (state.isUpdating) const LoadingIndicator(),
            ]));
      } else {
        return Scaffold(appBar: AppBar(), body: const LoadingIndicator());
      }
    });
  }

  IconButton _btnMetrics(BuildContext ctx, CollectionDetailLoadSuccess state) {
    return IconButton(
      tooltip: L10n.of(ctx).t8('Collection.metrics'),
      icon: const Icon(Icons.analytics_outlined),
      onPressed: () => _showMetrics(ctx, state),
    );
  }

  IconButton _btnShare(BuildContext ctx, CollectionDetailLoadSuccess state) {
    return IconButton(
        tooltip: L10n.of(ctx).t8('Collection.share'),
        icon: Icon(SystemUtil.isAppleSystem()
            ? CupertinoIcons.share
            : Icons.share_rounded),
        onPressed: () => _share(ctx, state));
  }

  Container _collectionInfo(
      BuildContext ctx, CollectionDetailLoadSuccess state) {
    return Container(
        color: Theme.of(ctx).colorScheme.surfaceContainerLowest,
        child: Material(
            type: MaterialType.transparency,
            child: CollectionContent(
              state.collection,
              hasFixedHeight: false,
            )));
  }

  void _showMetrics(BuildContext ctx, CollectionDetailLoadSuccess state) {
    // Fetch metrics if not already loaded
    if (!state.metricsLoaded && !state.isLoadingMetrics) {
      ctx.read<CollectionDetailBloc>().add(
            CollectionMetricsFetched(state.collection.id),
          );
    }

    // Show bottom sheet with current state
    if (state.metricsResponse != null) {
      MetricsBottomSheet.show(
        ctx,
        state.metricsResponse!,
        subscriberCount: state.collection.subscriberCount,
      );
    } else if (!state.isLoadingMetrics) {
      // Show loading indicator while fetching (only if not already loading)
      showDialog(
        context: ctx,
        barrierDismissible: false,
        builder: (context) => BlocListener<CollectionDetailBloc, CollectionDetailState>(
          listener: (context, newState) {
            if (newState is CollectionDetailLoadSuccess) {
              // Dismiss dialog when loading completes (success or error)
              if (!newState.isLoadingMetrics) {
                Navigator.of(context).pop(); // Close loading dialog
                if (newState.metricsResponse != null) {
                  MetricsBottomSheet.show(
                    context,
                    newState.metricsResponse!,
                    subscriberCount: newState.collection.subscriberCount,
                  );
                }
              }
            }
          },
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }
  }

  void _share(BuildContext ctx, CollectionDetailLoadSuccess collectionState) {
    final subject = '${L10n.of(ctx).t8('Collection.title')}: '
        '${collectionState.collection.name}';
    Share.share('$WEB_URL/collections/${collectionState.collection.id}\n\n'
        '$subject');
  }

  Widget _loadingIndicator(CollectionDetailLoadSuccess state) {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _loadingProgressFooter(CollectionDetailLoadSuccess state) {
    final progress = state.versesLoaded / state.totalVerses;
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LinearProgressIndicator(value: progress),
          const SizedBox(height: 8),
          Text('Loading verses: ${state.versesLoaded}/${state.totalVerses}'),
        ],
      ),
    );
  }
}
