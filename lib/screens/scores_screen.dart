import 'package:app_core/app_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/services/share/share.dart' as share;
import 'package:remem_me/widgets/widgets.dart';
import 'package:repository/repository.dart';

import '../dialogs/delete_old_scores_dialog.dart';
import '../models/undo.dart';
import '../theme.dart';
import '../util/build_context.dart';

class ThemedAppBar extends StatelessWidget implements PreferredSizeWidget {
  final AppBar child;

  const ThemedAppBar({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.twilight,
      child: child,
    );
  }

  @override
  Size get preferredSize => child.preferredSize;
}

enum ScoreMenuAction { deleteOld }

extension ScoreMenuInfo on ScoreMenuAction {
  IconData get icon {
    switch (this) {
      case ScoreMenuAction.deleteOld:
        return Icons.delete_sweep_rounded;
    }
  }
  
  String getTooltip(BuildContext context) {
    switch (this) {
      case ScoreMenuAction.deleteOld:
        return L10n.of(context).t8('Scores.deleteOld.tooltip');
    }
  }
  
  String getTitle(BuildContext context) {
    switch (this) {
      case ScoreMenuAction.deleteOld:
        return L10n.of(context).t8('Scores.deleteOld.title');
    }
  }
}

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
    return initialViewType?.tabIndex ?? ScoreViewType.day.tabIndex; // Default to NewScores tab (day view)
  }

  @override
  Widget build(BuildContext ctx) {
    final size = screenSize(ctx);
    return DefaultTabController(
      length: 3, // Changed from 4 to 3 after removing Retention tab
      child: Scaffold(
        appBar: ThemedAppBar(
          child: AppBar(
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
              PopupMenuButton<ScoreMenuAction>(
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (ScoreMenuAction action) => _handleMenuAction(ctx, action),
                tooltip: L10n.of(ctx).t8('Button.menu'),
                itemBuilder: (BuildContext context) => [
                  PopupMenuItem<ScoreMenuAction>(
                    value: ScoreMenuAction.deleteOld,
                    child: Row(
                      children: [
                        Icon(
                          ScoreMenuAction.deleteOld.icon,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            ScoreMenuAction.deleteOld.getTitle(ctx),
                            style: const TextStyle(fontSize: 16),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ],
          ),
        ),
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

  void _handleMenuAction(BuildContext ctx, ScoreMenuAction action) async {
    switch (action) {
      case ScoreMenuAction.deleteOld:
        await _showDeleteOldScoresDialog(ctx);
        break;
    }
  }

  Future<void> _showDeleteOldScoresDialog(BuildContext ctx) async {
    final result = await showDialog<LocalDate>(
      context: ctx,
      builder: (context) => const DeleteOldScoresDialog(),
    );
    
    if (result != null && mounted) {
      await _deleteOldScores(result);
    }
  }

  Future<void> _deleteOldScores(LocalDate cutoffDate) async {
    final scoresBloc = context.read<ScoresBloc>();
    final scoresState = scoresBloc.state;
    
    if (scoresState is EntitiesLoadSuccess<ScoreEntity>) {
      // Filter scores that are older than or equal to the cutoff date
      final scoresToDelete = scoresState.items
          .where((score) => score.date.compareTo(cutoffDate) <= 0)
          .toList();
      
      if (scoresToDelete.isNotEmpty) {
        // Mark scores as deleted
        final deletedScores = scoresToDelete
            .map((score) => score.copyWith(deleted: true))
            .toList();
        
        // Update the scores using EntitiesUpdated event
        scoresBloc.add(EntitiesUpdated<ScoreEntity>(deletedScores));
        
        // Create undo item
        I<UndoBloc>().add(UndoAdded([
          Undo(EntityAction.delete, scoresToDelete)
        ]));
        
        // Show confirmation message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(L10n.of(context).t8('Scores.deleteOld.success', [
                scoresToDelete.length.toString(),
                cutoffDate.formatDate(L10n.of(context).locale)
              ])),
              action: SnackBarAction(
                label: L10n.of(context).t8('General.undo'),
                onPressed: () => I<UndoBloc>().add(UndoApplied()),
              ),
            ),
          );
        }
      } else {
        // No scores to delete
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(L10n.of(context).t8('Scores.deleteOld.none')),
            ),
          );
        }
      }
    }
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
