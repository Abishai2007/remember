import 'package:app_core/app_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/metrics/metrics_response.dart';
import 'package:remem_me/paths/paths.dart';
import 'package:remem_me/widgets/collection/collection.dart';
import 'package:remem_me/widgets/metrics/metrics.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:remem_me/widgets/button/subscribe_button.dart';
import 'package:repository/repository.dart';
import 'package:share_plus/share_plus.dart';

typedef OnImportCallback = Function(List<VerseEntity> verses);

class CollectionDetailScreen extends StatefulWidget {
  final bool showMetricsOnLoad;

  const CollectionDetailScreen({
    super.key,
    this.showMetricsOnLoad = false,
  });

  @override
  State<CollectionDetailScreen> createState() => _CollectionDetailScreenState();
}

class _CollectionDetailScreenState extends State<CollectionDetailScreen> {
  bool _hasTriggeredMetrics = false;

  @override
  void didUpdateWidget(CollectionDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Detect when showMetricsOnLoad changes from false to true (e.g., metrics button clicked)
    if (!oldWidget.showMetricsOnLoad && widget.showMetricsOnLoad && !_hasTriggeredMetrics) {
      // Trigger auto-show on next frame (after build completes)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final state = context.read<CollectionDetailBloc>().state;
        if (state is CollectionDetailLoadSuccess && !state.loadingVerses) {
          _hasTriggeredMetrics = true;
          _autoShowMetrics(context, state);
        }
      });
    } else if (oldWidget.showMetricsOnLoad && !widget.showMetricsOnLoad) {
      // Reset flag when navigating away from metrics path (e.g., sheet closed)
      _hasTriggeredMetrics = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CollectionDetailBloc, CollectionDetailState>(
      listener: (context, state) {
        if (widget.showMetricsOnLoad &&
            !_hasTriggeredMetrics &&
            state is CollectionDetailLoadSuccess &&
            !state.loadingVerses) {
          _hasTriggeredMetrics = true;
          _autoShowMetrics(context, state);
        }
      },
      child: BlocBuilder<CollectionDetailBloc, CollectionDetailState>(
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
        },
      ),
    );
  }

  void _autoShowMetrics(BuildContext ctx, CollectionDetailLoadSuccess state) {
    if (state.collection.subscriberCount == 0) {
      // Show toast message for no subscribers
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        I<MessageService>().warn(L10n.of(ctx).t8('Collection.metricsNoSubscribers'));
      });
      return;
    }

    // Auto-show metrics bottom sheet
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _showMetrics(ctx, state);
    });
  }

  Future<void> _showMetricsSheet(
    BuildContext context,
    MetricsResponse response,
    int subscriberCount,
    int collectionId,
  ) async {
    await MetricsBottomSheet.show(
      context,
      response,
      subscriberCount: subscriberCount,
    );
    if (mounted) _onMetricsClosed(collectionId);
  }

  IconButton _btnMetrics(BuildContext ctx, CollectionDetailLoadSuccess state) {
    return IconButton(
      tooltip: L10n.of(ctx).t8('Collection.metrics'),
      icon: const Icon(Icons.analytics_outlined),
      onPressed: () => I<NavigationCubit>().go(CollectionMetricsPath(id: state.collection.id)),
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
      _showMetricsSheet(
        ctx,
        state.metricsResponse!,
        state.collection.subscriberCount,
        state.collection.id,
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
                  _showMetricsSheet(
                    context,
                    newState.metricsResponse!,
                    newState.collection.subscriberCount,
                    newState.collection.id,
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

  void _onMetricsClosed(int collectionId) {
    final nav = I<NavigationCubit>();
    final currentPath = nav.state;

    // Only update URL if still on metrics path
    // This check also protects against calling on disposed widgets:
    // If user navigates away, currentPath won't be CollectionMetricsPath
    if (currentPath is CollectionMetricsPath && currentPath.id == collectionId) {
      nav.go(CollectionDetailPath(id: collectionId));
      // propagates: false (default) → updates URL only, doesn't reload data
      // The CollectionDetailBloc's .distinct() check filters this navigation
      // since both paths are CollectionDetailPath with same id
    }
  }

  void _share(BuildContext ctx, CollectionDetailLoadSuccess collectionState) {
    final subject = '${L10n.of(ctx).t8('Collection.title')}: '
        '${collectionState.collection.name}';
    SharePlus.instance.share(ShareParams(
        text: '$WEB_URL/collections/${collectionState.collection.id}\n\n'
            '$subject'));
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
