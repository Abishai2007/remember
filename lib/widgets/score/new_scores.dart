import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:repository/repository.dart';

import '../../blocs/blocs.dart';
import '../widgets.dart';

enum ScoreViewType {
  day,
  week
}

class NewScores extends StatefulWidget {
  const NewScores({super.key});

  @override
  State<NewScores> createState() => _NewScoresState();
}

class _NewScoresState extends State<NewScores> {
  ScoreViewType _viewType = ScoreViewType.day;

  void _toggleViewType() {
    setState(() {
      _viewType = _viewType == ScoreViewType.day
          ? ScoreViewType.week
          : ScoreViewType.day;
    });
  }

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<ScoresBloc, EntitiesState<ScoreEntity>>(
      builder: (ctx, state) {
        if (state is EntitiesLoadInProgress<ScoreEntity>) {
          return const LoadingIndicator();
        } else if (state is EntitiesLoadSuccess<ScoreEntity>) {
          return Card(
            margin: const EdgeInsets.all(16),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: _viewType == ScoreViewType.day
                ? _buildDayView(ctx, state)
                : _buildWeekView(ctx, state),
          );
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }

  Widget _buildDayView(BuildContext ctx, EntitiesLoadSuccess<ScoreEntity> state) {
    final dayScores = ScoreService()
        .rangeDays(ScoreUtil.scoreDays(state.items), 6) // Changed from 7 to 6
        .values
        .toList();
    final weekScore = ScoreService()
        .totalScore(dayScores.map((score) => score.change).toList());

    return _buildScoreView(
      ctx,
      dayScores,
      weekScore,
      L10n.of(ctx).t8('Scores.newest.summary'),
      (score, _) => score.date.formatDayOfWeek(L10n.of(ctx).locale),
    );
  }

  Widget _buildWeekView(BuildContext ctx, EntitiesLoadSuccess<ScoreEntity> state) {
    // Get all day scores
    final allDayScores = ScoreUtil.scoreDays(state.items);

    // Create a new map for our custom week scores
    final customWeekScores = <String, WeekScore>{};
    final today = DateService().today;

    // Create 7 weekly periods, each representing 7 days
    for (int i = 0; i < 7; i++) {
      // Calculate the range for this week (7 days)
      // For week 0 (most recent): Today to (today-6)
      // For week 1: (today-7) to (today-13)
      // For week 2: (today-14) to (today-20)
      // And so on...
      final weekEndDate = today - (i * 7);
      final weekStartDate = weekEndDate - 6; // 7 days total (inclusive of end date)
      final weekKey = weekStartDate.formatIso();

      // Sum up the scores for the 7 days of this week
      int weekTotal = 0;
      for (int j = 0; j < 7; j++) {
        final dayDate = weekStartDate + j;
        final dayKey = dayDate.formatIso();
        weekTotal += allDayScores[dayKey]?.change ?? 0;
      }

      // Store the week score with the start date
      customWeekScores[weekKey] = WeekScore(weekStartDate, weekTotal);
    }

    // Convert to a list and reverse to get most recent first
    final weekScores = customWeekScores.values.toList().reversed.toList();

    // Calculate total score from all weeks
    final totalScore = ScoreService()
        .totalScore(weekScores.map((score) => score.change).toList());

    return _buildScoreView(
      ctx,
      weekScores,
      totalScore,
      L10n.of(ctx).t8('Scores.newest.weekly'),
      (score, index) {
        // Label each bar with the end date of its period
        final weekStartDate = score.startDate;
        final weekEndDate = weekStartDate + 6;

        // For the most recent week (index 0), use today's date
        // For other weeks, use the end date of that week
        return weekEndDate.formatShortDate(L10n.of(ctx).locale);
      },
      weekMode: true,
    );
  }

  Widget _buildScoreView<T>(
    BuildContext ctx,
    List<T> data,
    int totalScore,
    String summaryText,
    String Function(T, int?) domainFn, {
    bool weekMode = false,
  }) {
    // Detect if we're in landscape mode
    final isLandscape = MediaQuery.of(ctx).orientation == Orientation.landscape;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, isLandscape ? 8 : 16, 16, isLandscape ? 4 : 8),
          child: Column(
            children: [
              if (isLandscape && I<CurrentAccount>().dailyGoal > 0)
                // In landscape mode, arrange score, goal progress, and view toggle in a single row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Score display with animation on the left
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TweenAnimationBuilder<int>(
                          tween: IntTween(begin: 0, end: totalScore),
                          duration: const Duration(milliseconds: 800),
                          builder: (context, value, child) {
                            return Row(
                              children: [
                                Icon(
                                  Icons.stars_rounded,
                                  color: Theme.of(ctx).colorScheme.secondary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  value.toString(),
                                  style: Theme.of(ctx).textTheme.headlineMedium!.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: Theme.of(ctx).colorScheme.secondary),
                                ),
                              ],
                            );
                          },
                        ),
                        // Summary text with tooltip
                        Tooltip(
                          message: weekMode
                              ? L10n.of(ctx).t8('Scores.weekly.tooltip')
                              : L10n.of(ctx).t8('Scores.daily.tooltip'),
                          child: Text(
                            summaryText,
                            style: Theme.of(ctx).textTheme.bodySmall,
                            textAlign: TextAlign.start,
                          ),
                        ),
                      ],
                    ),

                    // Goal progress indicator in the middle - expanded to take available space
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final dailyGoal = I<CurrentAccount>().dailyGoal;
                            final weeklyGoal = dailyGoal * 7;

                            // Use weekly goal for both views, as requested
                            final goal = weekMode ? 7 * weeklyGoal : weeklyGoal;

                            // Prevent division by zero and NaN values
                            final progress = goal > 0 ? (totalScore / goal) : 0.0;
                            final isAchieved = totalScore >= goal;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      L10n.of(ctx).t8('Scores.goal.progress'),
                                      style: Theme.of(ctx).textTheme.bodySmall,
                                    ),
                                    Text(
                                      '${totalScore}/${goal}',
                                      style: Theme.of(ctx).textTheme.bodySmall!.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: isAchieved
                                            ? Theme.of(ctx).colorScheme.secondary
                                            : Theme.of(ctx).colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Stack(
                                  children: [
                                    // Background bar
                                    Container(
                                      height: 8,
                                      width: constraints.maxWidth,
                                      decoration: BoxDecoration(
                                        color: Theme.of(ctx).colorScheme.surfaceVariant,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                    // Progress bar
                                    AnimatedContainer(
                                      duration: const Duration(milliseconds: 500),
                                      curve: Curves.easeOutCubic,
                                      height: 8,
                                      width: constraints.maxWidth * math.min(1.0, progress),
                                      decoration: BoxDecoration(
                                        color: isAchieved
                                            ? Theme.of(ctx).colorScheme.secondary
                                            : Theme.of(ctx).colorScheme.tertiary,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),

                    // View toggle buttons on the right
                    Container(
                      height: 36,
                      decoration: BoxDecoration(
                        color: Theme.of(ctx).colorScheme.surfaceVariant.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Stack(
                        children: [
                          // Animated selection indicator
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeInOut,
                            left: _viewType == ScoreViewType.day ? 0 : 36,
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
                          // Toggle buttons
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Daily view button
                              Tooltip(
                                message: L10n.of(ctx).t8('Scores.view.day'),
                                child: InkWell(
                                  borderRadius: const BorderRadius.horizontal(
                                    left: Radius.circular(20),
                                    right: Radius.zero,
                                  ),
                                  onTap: () {
                                    if (_viewType != ScoreViewType.day) {
                                      setState(() {
                                        _viewType = ScoreViewType.day;
                                      });
                                    }
                                  },
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.calendar_view_day,
                                      size: 20,
                                      color: _viewType == ScoreViewType.day
                                          ? Theme.of(ctx).colorScheme.onSecondaryContainer
                                          : Theme.of(ctx).colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                              // Weekly view button
                              Tooltip(
                                message: L10n.of(ctx).t8('Scores.view.week'),
                                child: InkWell(
                                  borderRadius: const BorderRadius.horizontal(
                                    left: Radius.zero,
                                    right: Radius.circular(20),
                                  ),
                                  onTap: () {
                                    if (_viewType != ScoreViewType.week) {
                                      setState(() {
                                        _viewType = ScoreViewType.week;
                                      });
                                    }
                                  },
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.calendar_view_week,
                                      size: 20,
                                      color: _viewType == ScoreViewType.week
                                          ? Theme.of(ctx).colorScheme.onSecondaryContainer
                                          : Theme.of(ctx).colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              else
                // In portrait mode, use the original layout
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Score display with animation and summary text
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TweenAnimationBuilder<int>(
                          tween: IntTween(begin: 0, end: totalScore),
                          duration: const Duration(milliseconds: 800),
                          builder: (context, value, child) {
                            return Row(
                              children: [
                                Icon(
                                  Icons.stars_rounded,
                                  color: Theme.of(ctx).colorScheme.secondary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  value.toString(),
                                  style: Theme.of(ctx).textTheme.headlineMedium!.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: Theme.of(ctx).colorScheme.secondary),
                                ),
                              ],
                            );
                          },
                        ),
                        // Summary text with tooltip placed under the score
                        Tooltip(
                          message: weekMode
                              ? L10n.of(ctx).t8('Scores.weekly.tooltip')
                              : L10n.of(ctx).t8('Scores.daily.tooltip'),
                          child: Text(
                            summaryText,
                            style: Theme.of(ctx).textTheme.bodyMedium,
                            textAlign: TextAlign.start,
                          ),
                        ),
                      ],
                    ),

                    // Improved view toggle with animated container and custom styling
                    Container(
                      height: 36,
                      decoration: BoxDecoration(
                        color: Theme.of(ctx).colorScheme.surfaceVariant.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Stack(
                        children: [
                          // Animated selection indicator
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeInOut,
                            left: _viewType == ScoreViewType.day ? 0 : 36,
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
                          // Toggle buttons
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Daily view button
                              Tooltip(
                                message: L10n.of(ctx).t8('Scores.view.day'),
                                child: InkWell(
                                  borderRadius: const BorderRadius.horizontal(
                                    left: Radius.circular(20),
                                    right: Radius.zero,
                                  ),
                                  onTap: () {
                                    if (_viewType != ScoreViewType.day) {
                                      setState(() {
                                        _viewType = ScoreViewType.day;
                                      });
                                    }
                                  },
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.calendar_view_day,
                                      size: 20,
                                      color: _viewType == ScoreViewType.day
                                          ? Theme.of(ctx).colorScheme.onSecondaryContainer
                                          : Theme.of(ctx).colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                              // Weekly view button
                              Tooltip(
                                message: L10n.of(ctx).t8('Scores.view.week'),
                                child: InkWell(
                                  borderRadius: const BorderRadius.horizontal(
                                    left: Radius.zero,
                                    right: Radius.circular(20),
                                  ),
                                  onTap: () {
                                    if (_viewType != ScoreViewType.week) {
                                      setState(() {
                                        _viewType = ScoreViewType.week;
                                      });
                                    }
                                  },
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.calendar_view_week,
                                      size: 20,
                                      color: _viewType == ScoreViewType.week
                                          ? Theme.of(ctx).colorScheme.onSecondaryContainer
                                          : Theme.of(ctx).colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

              // Only show the goal progress in portrait mode or if dailyGoal is not set
              if (!isLandscape && I<CurrentAccount>().dailyGoal > 0)
                Column(
                  children: [
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final dailyGoal = I<CurrentAccount>().dailyGoal;
                          final weeklyGoal = dailyGoal * 7;

                          // Use weekly goal for both views, as requested
                          final goal = weekMode ? 7 * weeklyGoal : weeklyGoal;

                          // Prevent division by zero and NaN values
                          final progress = goal > 0 ? (totalScore / goal) : 0.0;
                          final isAchieved = totalScore >= goal;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    L10n.of(ctx).t8('Scores.goal.progress'),
                                    style: Theme.of(ctx).textTheme.bodySmall,
                                  ),
                                  Text(
                                    '${totalScore}/${goal}',
                                    style: Theme.of(ctx).textTheme.bodySmall!.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: isAchieved
                                          ? Theme.of(ctx).colorScheme.secondary
                                          : Theme.of(ctx).colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Stack(
                                children: [
                                  // Background bar
                                  Container(
                                    height: 8,
                                    width: constraints.maxWidth,
                                    decoration: BoxDecoration(
                                      color: Theme.of(ctx).colorScheme.surfaceVariant,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  // Progress bar
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 500),
                                    curve: Curves.easeOutCubic,
                                    height: 8,
                                    width: constraints.maxWidth * math.min(1.0, progress),
                                    decoration: BoxDecoration(
                                      color: isAchieved
                                          ? Theme.of(ctx).colorScheme.secondary
                                          : Theme.of(ctx).colorScheme.tertiary,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),

              // Add a smaller divider in landscape mode
              Divider(height: isLandscape ? 16 : 24),
            ],
          ),
        ),

        // Chart section with more space in landscape mode
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(4, isLandscape ? 0 : 4, 4, isLandscape ? 16 : 32),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Calculate dynamic bar width based on available width
                // Minimum width is 20, max is 60
                final dataCount = data.length;
                final availableWidth = constraints.maxWidth;
                // Allocate about 70% of available width for actual bars
                final totalBarAreaWidth = availableWidth * 0.7;
                // Calculate width per bar, with some spacing in mind
                double barWidth = math.min(60, math.max(20, totalBarAreaWidth / dataCount - 10));

                // Calculate the goal values
                final dailyGoal = I<CurrentAccount>().dailyGoal;
                final weeklyGoal = dailyGoal * 7;

                // For progress bar: Use weekly goal for daily view, 7*weekly goal for weekly view
                final progressBarGoal = weekMode ? 7 * weeklyGoal : weeklyGoal;

                // For chart: Use daily goal for daily view, weekly goal for weekly view
                final chartGoal = weekMode ? weeklyGoal : dailyGoal;

                return ScoreChart.fromScores<T>(
                  data: data,
                  domainFn: domainFn,
                  measureFn: (score, idx) {
                    return score is DayScore
                        ? score.change
                        : (score is WeekScore ? score.change : 0);
                  },
                  colorFn: (score, _) {
                    final scoreValue = score is DayScore
                        ? score.change
                        : (score is WeekScore ? score.change : 0);
                    return scoreValue >= chartGoal
                        ? Theme.of(ctx).colorScheme.secondary
                        : Theme.of(ctx).colorScheme.tertiary;
                  },
                  shouldShowLabel: (score, _) {
                    final value = score is DayScore
                        ? score.change
                        : (score is WeekScore ? score.change : 0);
                    return value > 0;
                  },
                  labelRotation: 30,
                  goal: chartGoal,
                  barWidth: barWidth,
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

