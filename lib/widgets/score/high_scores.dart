import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_core/app_core.dart';
import 'package:repository/repository.dart';

import '../../blocs/blocs.dart';
import '../../config/app_config.dart';
import '../../config/flavor.dart';
import '../widgets.dart';
import 'animated_score_display.dart';
import 'base_score_card.dart';

final _showStreakMilestones =
    kDebugMode || AppConfig.appFlavor == Flavor.alpha;

enum _MilestoneView { scores, streaks }

class HighScores extends StatefulWidget {
  const HighScores({super.key});

  @override
  State<HighScores> createState() => _HighScoresState();
}

class _HighScoresState extends State<HighScores> {
  _MilestoneView _view = _MilestoneView.scores;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ScoresBloc, EntitiesState<ScoreEntity>>(
      builder: (context, state) {
        if (state is EntitiesLoadInProgress<ScoreEntity>) {
          return const LoadingIndicator();
        } else if (state is EntitiesLoadSuccess<ScoreEntity>) {
          final isStreaks = _showStreakMilestones &&
              _view == _MilestoneView.streaks;

          final items = isStreaks
              ? ScoreUtil.streakMilestones(state.items,
                  today: I<DateService>().today)
              : ScoreUtil.highScores(state.items);

          final subtitle = isStreaks
              ? L10n.of(context).t8('Scores.longest.subtitle')
              : L10n.of(context).t8('Scores.highest.subtitle');

          return BaseScoreCard(
            subtitle: subtitle,
            headerWidget:
                _showStreakMilestones ? _buildViewToggle(context) : null,
            contentBuilder: items.isEmpty
                ? null
                : _buildList(context, items, isStreaks),
          );
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }

  Widget _buildViewToggle(BuildContext ctx) {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: Theme.of(ctx)
            .colorScheme
            .surfaceContainerHighest
            .withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            left: _view == _MilestoneView.scores ? 0 : 36,
            top: 0,
            bottom: 0,
            width: 36,
            child: Container(
              margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildToggleButton(
                ctx,
                _MilestoneView.scores,
                Icons.stars_rounded,
                isLeft: true,
              ),
              _buildToggleButton(
                ctx,
                _MilestoneView.streaks,
                Icons.local_fire_department_rounded,
                isRight: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton(
    BuildContext ctx,
    _MilestoneView view,
    IconData icon, {
    bool isLeft = false,
    bool isRight = false,
  }) {
    return InkWell(
      borderRadius: BorderRadius.horizontal(
        left: Radius.circular(isLeft ? 20 : 0),
        right: Radius.circular(isRight ? 20 : 0),
      ),
      onTap: () {
        if (_view != view) setState(() => _view = view);
      },
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 20,
          color: _view == view
              ? Theme.of(ctx).colorScheme.onSecondaryContainer
              : Theme.of(ctx).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildList(
      BuildContext context, List<DayScore> items, bool isStreaks) {
    final crossAxisCount = BaseScoreCard.calculateCrossAxisCount(context);

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisExtent: 60,
        mainAxisSpacing: 0,
        crossAxisSpacing: 16,
      ),
      itemBuilder: (ctx, i) {
        final Widget item = _buildScoreItem(ctx, items[i], i, isStreaks);

        final bool isLastInColumn =
            i % crossAxisCount == crossAxisCount - 1;

        if (crossAxisCount == 1) {
          final bool needsHorizontalDivider = i < items.length - 1;
          return Column(
            children: [
              Expanded(child: item),
              if (needsHorizontalDivider)
                const Divider(thickness: 0.5, height: 1),
            ],
          );
        } else {
          final bool needsVerticalDivider = !isLastInColumn;
          return Row(
            children: [
              Expanded(child: item),
              if (needsVerticalDivider)
                const VerticalDivider(
                  width: 1,
                  thickness: 0.5,
                  color: Colors.grey,
                ),
            ],
          );
        }
      },
    );
  }

  Widget _buildScoreItem(
      BuildContext context, DayScore score, int index, bool isStreaks) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context)
                  .colorScheme
                  .primaryFixed
                  .withAlpha((0.9 * 255).round()),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context)
                      .shadowColor
                      .withAlpha((0.1 * 255).round()),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Center(
              child: Text(
                (index + 1).toString(),
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          Container(
            alignment: Alignment.centerRight,
            width: isLandscape ? 120 : 100,
            child: AnimatedScoreDisplay(
              score: score.change,
              icon: isStreaks
                  ? Icons.local_fire_department_rounded
                  : Icons.stars_rounded,
              color: Theme.of(context).colorScheme.secondary,
              textStyle:
                  Theme.of(context).textTheme.headlineSmall!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
              isTopScore: index == 0,
              spacing: 4,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  score.date.formatDayOfWeek(L10n.of(context).locale),
                  style: Theme.of(context).textTheme.bodyMedium,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 0),
                Text(
                  score.date.formatDate(L10n.of(context).locale),
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: Theme.of(context)
                            .textTheme
                            .bodySmall!
                            .color!
                            .withAlpha((0.7 * 255).round()),
                        height: 0.9,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
