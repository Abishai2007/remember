import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/widgets/widgets.dart';

import '../theme.dart';
import '../util/build_context.dart';

class ScoresScreen extends StatelessWidget {
  const ScoresScreen({super.key});

  @override
  Widget build(BuildContext ctx) {
    final size = screenSize(ctx);
    return DefaultTabController(
      length: 3, // Changed from 4 to 3 after removing Retention tab
      child: Scaffold(
        backgroundColor: Theme.of(ctx).colorScheme.surfaceContainerLow,
        appBar: AppBar(
          titleSpacing: screenSize(ctx) != ScreenSize.small ? 16.0 : 0.0,
          title: Text(L10n.of(ctx).t8('Scores.title.full')),
        ),
        body: Column(
          children: [
            TabBar(
              labelColor: Theme.of(ctx).colorScheme.primary,
              indicatorColor: Theme.of(ctx).colorScheme.primary,
              indicatorWeight: 3,
              tabs: [
                _buildScrollableTab(ctx, 'Scores.newest.title'),
                _buildScrollableTab(ctx, 'Scores.total.title'),
                _buildScrollableTab(ctx, 'Scores.highest.title'),
              ],
            ),
            Divider(
              height: 0,
              thickness: 1,
              color: Theme.of(ctx).colorScheme.primary,
            ),
            const Expanded(
              child: SafeArea(
                child: TabBarView(
                  children: [
                    NewScores(),
                    TotalScores(),
                    HighScores(),
                  ],
                ),
              ),
            )
          ],
        ),
        drawer: size == ScreenSize.small ? NavDrawer() : null,
      ),
    );
  }

  Widget _buildScrollableTab(BuildContext ctx, String key) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 150), // Limit max width
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Tab(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Text(
            L10n.of(ctx).t8(key),
            overflow: TextOverflow.visible, // Allow text to overflow
            softWrap: false, // Prevent text from wrapping to the next line
          ),
        ),
      ),
    );
  }
}
