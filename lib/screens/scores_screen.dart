import 'package:app_core/app_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:remem_me/services/share/share.dart' as share;

import '../theme.dart';
import '../util/build_context.dart';

class ScoresScreen extends StatefulWidget {
  const ScoresScreen({super.key});

  @override
  State<ScoresScreen> createState() => _ScoresScreenState();
}

class _ScoresScreenState extends State<ScoresScreen> {
  final GlobalKey _screenshotKey = GlobalKey();
  int _currentTabIndex = 0;

  @override
  Widget build(BuildContext ctx) {
    final size = screenSize(ctx);
    return DefaultTabController(
      length: 3, // Changed from 4 to 3 after removing Retention tab
      child: Scaffold(
        backgroundColor: Theme.of(ctx).colorScheme.surfaceContainerLow,
        appBar: AppBar(
          titleSpacing: screenSize(ctx) != ScreenSize.small ? 16.0 : 0.0,
          title: Text(L10n.of(ctx).t8('Scores.title')),
          actions: [
            IconButton(
              icon: Icon(SystemUtil.isAppleSystem()
                  ? CupertinoIcons.share
                  : Icons.share_rounded),
              tooltip: L10n.of(ctx).t8('Scores.share'),
              onPressed: () => _shareCurrentTab(ctx),
            ),
          ],
        ),
        body: Column(
          children: [
            TabBar(
              labelColor: Theme.of(ctx).colorScheme.primary,
              labelPadding: EdgeInsets.symmetric(horizontal: 2.0),
              indicatorColor: Theme.of(ctx).colorScheme.primary,
              indicatorWeight: 3,
              onTap: (index) {
                setState(() {
                  _currentTabIndex = index;
                });
              },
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
            Expanded(
              child: SafeArea(
                child: RepaintBoundary(
                  key: _screenshotKey,
                  child: const TabBarView(
                    children: [
                      NewScores(),
                      TotalScores(),
                      HighScores(),
                    ],
                  ),
                ),
              ),
            )
          ],
        ),
        drawer: size == ScreenSize.small ? NavDrawer() : null,
      ),
    );
  }

  void _shareCurrentTab(BuildContext context) {
    String title;
    switch (_currentTabIndex) {
      case 0:
        title = L10n.of(context).t8('Scores.newest.title');
        break;
      case 1:
        title = L10n.of(context).t8('Scores.total.title');
        break;
      case 2:
        title = L10n.of(context).t8('Scores.highest.title');
        break;
      default:
        title = L10n.of(context).t8('Scores.title');
    }

    final text = '${L10n.of(context).t8('Scores.share.message')} - $title';

    // Call the shareWidgetScreenshot function directly from the share module
    share.shareWidgetScreenshot(
      _screenshotKey,
      title: title,
      text: text,
    );
  }

  Widget _buildScrollableTab(BuildContext ctx, String key) {
    return Container(
      //constraints: const BoxConstraints(maxWidth: 150), // Limit max width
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

