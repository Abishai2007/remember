import 'dart:math' show min, max;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:repository/repository.dart';
import 'package:repository/src/util/score_util.dart';

import '../../blocs/blocs.dart';
import '../widgets.dart';
import 'animated_score_display.dart';
import 'score_info_footer.dart';

enum ScoreViewType { day, week, calendar }

class NewScores extends StatefulWidget {
  final ScoreViewType initialViewType;

  const NewScores({super.key, this.initialViewType = ScoreViewType.day});

  @override
  State<NewScores> createState() => _NewScoresState();
}

class _NewScoresState extends State<NewScores> {
  late ScoreViewType _viewType;

  @override
  void initState() {
    super.initState();
    _viewType = widget.initialViewType;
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
                : _viewType == ScoreViewType.week
                    ? _buildWeekView(ctx, state)
                    : _buildCalendarView(ctx, state),
          );
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }

  Widget _buildDayView(
      BuildContext ctx, EntitiesLoadSuccess<ScoreEntity> state) {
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

  Widget _buildWeekView(
      BuildContext ctx, EntitiesLoadSuccess<ScoreEntity> state) {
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
      final weekStartDate =
          weekEndDate - 6; // 7 days total (inclusive of end date)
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

  Widget _buildCalendarView(
      BuildContext ctx, EntitiesLoadSuccess<ScoreEntity> state) {
    // Get all day scores
    final allDayScores = ScoreUtil.scoreDays(state.items);
    final today = DateService().today;
    final locale = L10n.of(ctx).locale;

    // Calculate the range for the calendar view
    final startDate = today - 48; // 49 days including today

    // Calculate the end date of the calendar view
    // This should be the Saturday of the week containing today
    final endOfWeek = _getEndOfWeek(today);

    // Calculate the start date for the 49-day period
    final targetStartDate = today - 48;

    // Start with the Sunday of the week containing the targetStartDate
    final firstSunday = targetStartDate.startOfWeek();

    // Calculate the total score for the past 49 days (including today)
    int totalScore = 0;
    for (int i = 0; i <= 48; i++) {
      final date = today - i;
      final dateKey = date.formatIso();
      totalScore += allDayScores[dateKey]?.change ?? 0;
    }

    // Calculate streak
    final streak = ScoreUtil.getStreak((scores: state.items, today: today));
    final hasStreak = streak != null && streak.value > 0;
    final isStale = hasStreak && streak.date < today;

    // Get current month and year using LocalDate and proper localization
    // Detect if we're in landscape mode
    final isLandscape = MediaQuery.of(ctx).orientation == Orientation.landscape;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 640;

    final firstDisplayedDate = firstSunday;
    final lastDisplayedDate = firstSunday + 55; // 56 items, 0-indexed

    final firstMonthYear = firstDisplayedDate.yMMMM(locale);
    final lastMonthYear = lastDisplayedDate.yMMMM(locale);

    final firstMonthYearText = Text(
      firstMonthYear,
      style: Theme.of(ctx).textTheme.bodySmall,
      softWrap: false,
    );

    final lastMonthYearText = Text(
      lastMonthYear,
      style: Theme.of(ctx).textTheme.bodySmall,
      softWrap: false,
      textAlign: TextAlign.right,
    );

    return Column(
      children: [
        // Header with total score, goal progress, and view toggle
        Padding(
          padding: EdgeInsets.fromLTRB(16, isLandscape ? 8 : 16, 16, 0),
          child: Column(
            children: [
              // Header section with score display, goal progress, and view toggle
              if (isLandscape)
                _buildLandscapeHeader(ctx, totalScore, '', false,
                    viewType: _viewType,
                    streak: streak, hasStreak: hasStreak, isStale: isStale)
              else
                _buildPortraitHeader(ctx, totalScore, '', false,
                    viewType: _viewType,
                    streak: streak, hasStreak: hasStreak, isStale: isStale),

              // Streak display in portrait mode
              // if (!isLandscape)
              //   _buildStreakDisplay(ctx, streak, hasStreak, isStale),

              // Divider with dynamic height
              Divider(thickness: 0.5, height: 8),

              // Month and year header with proper localization
              if (!isLandscape || !isSmallScreen)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Align(alignment: Alignment.centerLeft, child: firstMonthYearText),
                      Align(alignment: Alignment.centerRight, child: lastMonthYearText),
                    ],
                  ),
                )
            ],
          ),
        ),

        // Calendar grid in expanded area with weekday labels
        if (isLandscape && isSmallScreen)
          Expanded(
              child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                firstMonthYearText,
                Spacer(),
                _buildCalendar(
                    ctx, firstSunday, today, startDate, allDayScores, 320),
                Spacer(),
                lastMonthYearText,
              ],
            ),
          ))
        else
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Center(
                child: _buildCalendar(
                    ctx, firstSunday, today, startDate, allDayScores, 480),
              ),
            ),
          ),

        // Account info footer (calendar already shows date)
        const ScoreInfoFooter(showDate: false),
      ],
    );
  }

  Widget _buildCalendar(
      BuildContext ctx,
      LocalDate firstSunday,
      LocalDate today,
      LocalDate startDate,
      Map<String, DayScore> allDayScores,
      [double maxWidth = 400]) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Column(
        children: [
          // Weekday labels
          _buildWeekdayLabels(ctx),

          // Small gap between labels and grid
          const SizedBox(height: 4),

          // Calendar grid
          Expanded(
            child: _buildCalendarGrid(
              ctx,
              firstSunday,
              today,
              startDate,
              allDayScores,
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to get the end of the week (Saturday) for a given date
  LocalDate _getEndOfWeek(LocalDate date) {
    final dateTime = date.toDateTimeLocal();
    // Get days until Saturday (where Saturday is 6 and Sunday is 0)
    final daysUntilSaturday = 6 - dateTime.weekday % 7;
    return date + daysUntilSaturday;
  }

  Widget _buildWeekdayLabels(BuildContext ctx) {
    final locale = L10n.of(ctx).locale;

    // Get localized weekday abbreviations using Intl package
    // Start with Sunday (index 0) and get first letter of each day name
    final weekdayLabels = List.generate(7, (index) {
      // Create a DateTime for a day in 2023 where January 1st was a Sunday
      // Then add index to get subsequent days of the week
      final day = DateTime.utc(2023, 1, 1 + index);
      // Format the day using E (abbreviated weekday) and take first letter
      final dayName = DateFormat.E(locale.toLanguageTag()).format(day);
      return dayName.substring(0, 1).toUpperCase();
    });

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(
        7,
        (index) => Expanded(
          child: Text(
            weekdayLabels[index],
            style: Theme.of(ctx).textTheme.bodySmall!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildCalendarGrid(
    BuildContext ctx,
    LocalDate firstSunday,
    LocalDate today,
    LocalDate startDate,
    Map<String, DayScore> dayScores,
  ) {
    final dailyGoal = I<CurrentAccount>().dailyGoal;
    int? currentMonth;
    bool isAlternateMonth = false;

    return SingleChildScrollView(
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(), // Disable GridView's own scrolling
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 7, // 7 days per week
          childAspectRatio: 1.0,
          crossAxisSpacing: 4.0,
          mainAxisSpacing: 4.0,
        ),
        itemCount: 56, // 8 weeks × 7 days
        itemBuilder: (context, index) {
          final date = firstSunday + index;
          final dateKey = date.formatIso();
          final score = dayScores[dateKey]?.change ?? 0;

          // Determine if this date is in the active range (last 49 days)
          final isInActiveRange = date >= startDate && date <= today;
          final isToday = date == today;

          // For dates in the active range, check if they reached the goal
          final hasReachedGoal = isInActiveRange && score >= dailyGoal;
          final hasScore = isInActiveRange && score > 0;

          // Check for month change to alternate background colors
          if (currentMonth == null || date.month != currentMonth) {
            currentMonth = date.month;
            isAlternateMonth = !isAlternateMonth;
          }

          return _buildCalendarDayCell(
            ctx,
            date,
            score,
            isInActiveRange,
            isToday,
            hasReachedGoal,
            hasScore,
            isAlternateMonth,
          );
        },
      ),
    );
  }

  Widget _buildCalendarDayCell(
    BuildContext ctx,
    LocalDate date,
    int score,
    bool isInActiveRange,
    bool isToday,
    bool hasReachedGoal,
    bool hasScore,
    bool isAlternateMonth,
  ) {
    // Determine the cell appearance based on conditions
    Color cellBaseColor = isAlternateMonth
        ? Theme.of(ctx).colorScheme.surfaceVariant.withOpacity(0.2)
        : Theme.of(ctx).colorScheme.surface;
    Color textColor;

    Color backgroundColor;
    if (!isInActiveRange) {
      // Disabled appearance for days outside the active range
      backgroundColor = cellBaseColor.withOpacity(0.3);
      textColor = Theme.of(ctx).colorScheme.onSurface.withOpacity(0.4);
    } else if (hasReachedGoal) {
      // Secondary color for days that reached the goal
      backgroundColor = Color.alphaBlend(
          Theme.of(ctx).colorScheme.secondary.withOpacity(0.2), cellBaseColor);
      textColor = Theme.of(ctx).colorScheme.onSurface;
    } else if (hasScore) {
      // Tertiary color for days with scores that didn't reach the goal
      backgroundColor = Color.alphaBlend(
          Theme.of(ctx).colorScheme.tertiary.withOpacity(0.2), cellBaseColor);
      textColor = Theme.of(ctx).colorScheme.onSurface;
    } else {
      // Default appearance for days without scores
      backgroundColor = cellBaseColor;
      textColor = Theme.of(ctx).colorScheme.onSurface;
    }

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: isToday
            ? Border.all(
                color: Theme.of(ctx).colorScheme.primary,
                width: 2,
              )
            : null,
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            const SizedBox.shrink(),
            Text(
              date.toDateTimeLocal().day.toString(),
              style: Theme.of(ctx).textTheme.bodySmall!.copyWith(
                    fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                    color: textColor,
                    height: 1,
                  ),
            ),
            if (isInActiveRange && hasScore)
              // Score value - only show for days with scores to save space
              Text(
                score.toString(),
                style: Theme.of(ctx).textTheme.bodySmall!.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: hasReachedGoal
                        ? Theme.of(ctx).colorScheme.secondary
                        : Theme.of(ctx).colorScheme.tertiary,
                    height: 1),
              )
            // Show a dash for days in active range without a score
            else if (isInActiveRange)
              Text(
                "–", // em dash to indicate no score
                style: Theme.of(ctx).textTheme.bodySmall!.copyWith(
                    fontSize: 10,
                    color:
                        Theme.of(ctx).colorScheme.onSurface.withOpacity(0.5),
                    height: 1),
              ),
            const SizedBox.shrink(),
          ],
        ),
      ),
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
    final hasGoal = I<CurrentAccount>().dailyGoal > 0;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
              16, isLandscape ? 8 : 16, 16, isLandscape ? 4 : 8),
          child: Column(
            children: [
              // Header section with score display, goal progress, and view toggle
              if (isLandscape && hasGoal)
                _buildLandscapeHeader(ctx, totalScore, summaryText, weekMode,
                    viewType: _viewType)
              else
                _buildPortraitHeader(ctx, totalScore, summaryText, weekMode,
                    viewType: _viewType),

              // Goal progress indicator in portrait mode
              if (!isLandscape && hasGoal)
                _buildGoalProgressIndicator(ctx, totalScore, weekMode),

              // Divider with dynamic height
              Divider(height: isLandscape ? 16 : 24),
            ],
          ),
        ),

        // Chart section
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
                4, isLandscape ? 0 : 4, 4, isLandscape ? 16 : 32),
            child: _buildChart(ctx, data, totalScore, domainFn, weekMode),
          ),
        ),

        // Account and date info footer
        ScoreInfoFooter(
          // Only show date in day view as week view already shows dates
          showDate: !weekMode,
        ),
      ],
    );
  }

  // Builds the header section for landscape mode with score, goal, and toggle in a row
  Widget _buildLandscapeHeader(BuildContext ctx, int totalScore,
      String summaryText, bool weekMode,
      {ScoreViewType? viewType,
      ({LocalDate date, int value})? streak,
      bool? hasStreak,
      bool? isStale}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Left section (Score or Streak)
            if (viewType == ScoreViewType.calendar)
              Flexible(
                child: _buildStreakDisplay(ctx, streak, hasStreak!, isStale!),
              )
            else
              Flexible(
                child: _buildScoreDisplay(ctx, totalScore, weekMode, isCompact: true),
              ),

            // Middle section (Goal)
            if (viewType != ScoreViewType.calendar)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: _buildGoalProgressBar(ctx, totalScore, weekMode),
                ),
              ),

            // View toggle on the right
            _buildViewToggle(ctx),
          ],
        ),
        // Summary text shown below the row
        _buildSummaryText(ctx, summaryText,
            isCompact: true,
            viewType: viewType,
            streak: streak,
            hasStreak: hasStreak,
            isStale: isStale),
      ],
    );
  }

  // Builds the header section for portrait mode
  Widget _buildPortraitHeader(BuildContext ctx, int totalScore,
      String summaryText, bool weekMode,
      {ScoreViewType? viewType,
      ({LocalDate date, int value})? streak,
      bool? hasStreak,
      bool? isStale}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left section (Score or Streak)
            if (viewType == ScoreViewType.calendar)
              Flexible(
                child: _buildStreakDisplay(ctx, streak, hasStreak!, isStale!),
              )
            else
              Flexible(
                child: _buildScoreDisplay(ctx, totalScore, weekMode),
              ),

            // View toggle
            _buildViewToggle(ctx),
          ],
        ),
        // Summary text shown below the row
        _buildSummaryText(ctx, summaryText,
            isCompact: true,
            viewType: viewType,
            streak: streak,
            hasStreak: hasStreak,
            isStale: isStale),
      ],
    );
  }

  // Helper method to build the summary text display
  Widget _buildSummaryText(BuildContext ctx, String summaryText,
      {bool isCompact = false,
      ScoreViewType? viewType,
      ({LocalDate date, int value})? streak,
      bool? hasStreak,
      bool? isStale}) {
    String textToDisplay = summaryText;
    if (viewType == ScoreViewType.calendar && hasStreak != null) {
      String streakStateText;
      if (!hasStreak) {
        streakStateText = L10n.of(ctx).t8('Streak.day.none');
      } else {
        if (isStale!) {
          streakStateText = L10n.of(ctx).t8('Streak.state.stale');
        } else {
          streakStateText = L10n.of(ctx).t8('Streak.state.active');
        }
      }
      textToDisplay = L10n.of(ctx).joinSentences(
        streak!.value == 1
            ? L10n.of(ctx).t8('Streak.day')
            : L10n.of(ctx).t8('Streak.days'),
        streakStateText,
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 4.0),
      child: Text(
        textToDisplay,
        style: isCompact
            ? Theme.of(ctx).textTheme.bodySmall
            : Theme.of(ctx).textTheme.bodyMedium,
        textAlign: TextAlign.start,
      ),
    );
  }

  // Builds the streak info display for the calendar view
  Widget _buildStreakDisplay(BuildContext ctx,
      ({LocalDate date, int value})? streak, bool hasStreak, bool isStale) {
    Color color;
    String streakStateText;

    if (!hasStreak) {
      color = Theme.of(ctx).disabledColor;
      streakStateText = L10n.of(ctx).t8('Streak.day.none');
    } else {
      if (isStale) {
        color = Theme.of(ctx).colorScheme.tertiary; // Stale color
        streakStateText = L10n.of(ctx).t8('Streak.state.stale');
      } else {
        color = Theme.of(ctx).colorScheme.secondary; // Active color
        streakStateText = L10n.of(ctx).t8('Streak.state.active');
      }
    }

    return AnimatedScoreDisplay(
      score: hasStreak ? streak!.value : 0,
      icon: Icons.local_fire_department_rounded,
      color: color,
      textStyle: Theme.of(ctx).textTheme.headlineMedium!.copyWith(
            fontWeight: FontWeight.w700,
          ),
      spacing: 8,
    );
  }

  // Builds the score display with animation
  Widget _buildScoreDisplay(BuildContext ctx, int totalScore, bool weekMode,
      {bool isCompact = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AnimatedScoreDisplay(
              score: totalScore,
              icon: Icons.stars_rounded,
              color: Theme.of(ctx).colorScheme.secondary,
              textStyle: Theme.of(ctx).textTheme.headlineMedium!.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
              spacing: 8,
            ),
          ],
        ),
      ],
    );
  }

  // Builds the goal progress indicator as a separate widget for portrait mode
  Widget _buildGoalProgressIndicator(
      BuildContext ctx, int totalScore, bool weekMode) {
    return Padding(
      padding:
          const EdgeInsets.only(top: 16.0, bottom: 12.0, left: 8.0, right: 8.0),
      child: _buildGoalProgressBar(ctx, totalScore, weekMode),
    );
  }

  // Builds the actual goal progress bar
  Widget _buildGoalProgressBar(
      BuildContext ctx, int totalScore, bool weekMode) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final dailyGoal = I<CurrentAccount>().dailyGoal;
        final weeklyGoal = dailyGoal * 7;
        final calendarGoal = dailyGoal * 49; // 49 days for calendar view

        // Use appropriate goal based on view mode
        final goal = weekMode
            ? 7 * weeklyGoal
            : _viewType == ScoreViewType.calendar
                ? calendarGoal
                : weeklyGoal;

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
                  width: constraints.maxWidth * min(1.0, progress),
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
    );
  }

  // Builds the view toggle buttons
  Widget _buildViewToggle(BuildContext ctx) {
    return Container(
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
            left: _viewType == ScoreViewType.day
                ? 0
                : _viewType == ScoreViewType.week
                    ? 36
                    : 72,
            // 3 positions now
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
              _buildToggleButton(
                ctx,
                ScoreViewType.day,
                Icons.calendar_view_day,
                'Scores.view.day',
                true,
                false,
              ),
              // Weekly view button
              _buildToggleButton(
                ctx,
                ScoreViewType.week,
                Icons.calendar_view_week,
                'Scores.view.week',
                false,
                false,
              ),
              // Calendar view button
              _buildToggleButton(
                ctx,
                ScoreViewType.calendar,
                Icons.calendar_month,
                'Scores.view.calendar',
                false,
                true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Builds a single toggle button
  Widget _buildToggleButton(
    BuildContext ctx,
    ScoreViewType viewType,
    IconData icon,
    String tooltipKey,
    bool isLeftButton,
    bool isRightButton,
  ) {
    return Tooltip(
      message: L10n.of(ctx).t8(tooltipKey),
      child: InkWell(
        borderRadius: BorderRadius.horizontal(
          left: Radius.circular(isLeftButton ? 20 : 0),
          right: Radius.circular(isRightButton ? 20 : 0),
        ),
        onTap: () {
          if (_viewType != viewType) {
            setState(() {
              _viewType = viewType;
            });
          }
        },
        child: Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 20,
            color: _viewType == viewType
                ? Theme.of(ctx).colorScheme.onSecondaryContainer
                : Theme.of(ctx).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  // Builds the chart section
  Widget _buildChart<T>(BuildContext ctx, List<T> data, int totalScore,
      String Function(T, int?) domainFn, bool weekMode) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate dynamic bar width based on available width
        final dataCount = data.length;
        final availableWidth = constraints.maxWidth;
        // Allocate about 70% of available width for actual bars
        final totalBarAreaWidth = availableWidth * 0.7;
        // Calculate width per bar, with some spacing in mind
        double barWidth =
            min(60, max(20, totalBarAreaWidth / dataCount - 10));

        // Calculate the goal values
        final dailyGoal = I<CurrentAccount>().dailyGoal;
        final weeklyGoal = dailyGoal * 7;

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
    );
  }
}
