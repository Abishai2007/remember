import 'package:app_core/app_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:remem_me/services/share/share.dart' as share;
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/paths/paths.dart';

import '../theme.dart';
import '../util/build_context.dart';

import 'package:remem_me/widgets/score/new_scores.dart';

class ScoresScreen extends StatefulWidget {
  final ScoreViewType? initialViewType;

  const ScoresScreen({super.key, this.initialViewType});

  @override
  State<ScoresScreen> createState() => _ScoresScreenState();
}

class _ScoresScreenState extends State<ScoresScreen> {
  final GlobalKey _screenshotKey = GlobalKey();
  late int _currentTabIndex;

  @override
  void initState() {
    super.initState();
    _currentTabIndex = _getInitialTabIndex(widget.initialViewType);
  }

  int _getInitialTabIndex(ScoreViewType? initialViewType) {
    if (initialViewType == ScoreViewType.calendar) {
      return 0; // NewScores tab
    } else if (initialViewType == ScoreViewType.week) {
      return 1; // TotalScores tab
    } else if (initialViewType == ScoreViewType.day) {
      return 2; // HighScores tab
    }
    return 0; // Default to NewScores tab
  }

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
            ]),
        body: Column(children: [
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
                      child: TabBarView(children: [
                        NewScores(initialViewType: widget.initialViewType ?? ScoreViewType.day),
                        TotalScores(),
                        HighScores(),
                      ])))),
        ]),
        drawer: size == ScreenSize.small ? NavDrawer() : null,
      ),
    );
  }

  void _shareCurrentTab(BuildContext ctx) {
    String tabLabel;
    switch (_currentTabIndex) {
      case 0:
        tabLabel = L10n.of(ctx).t8('Scores.newest.title');
        break;
      case 1:
        tabLabel = L10n.of(ctx).t8('Scores.total.title');
        break;
      case 2:
        tabLabel = L10n.of(ctx).t8('Scores.highest.title');
        break;
      default:
        tabLabel = L10n.of(ctx).t8('Scores.title');
    }
    final appName = L10n.of(ctx).t8('App.name');
    final scoresTitle = L10n.of(ctx).t8('Scores.title');
    final message = L10n.of(ctx).t8('Scores.share.message');
    final localePath = L10n.of(ctx).t8('Documentation.path');

    // Call the shareWidgetScreenshot function directly from the share module
    share.shareWidgetScreenshot(
      _screenshotKey,
      title: '$appName - $scoresTitle',
      text: '$message - $tabLabel • https://www.remem.me/$localePath',
    );
  }

  Widget _buildScrollableTab(BuildContext ctx, String key) {
    return Tab(
        child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Text(
              L10n.of(ctx).t8(key),
              overflow: TextOverflow.visible, // Allow text to overflow
              softWrap: false, // Prevent text from wrapping to the next line
            )));
  }
}
