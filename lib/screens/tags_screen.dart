import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/verses/verses_event.dart';
import 'package:remem_me/dialogs/dialogs.dart';
import 'package:remem_me/services/subscription_service.dart';
import 'package:repository/repository.dart';
import 'package:share_plus/share_plus.dart';

import '../models/tip.dart';
import '../paths/paths.dart';
import '../util/build_context.dart';
import '../widgets/widgets.dart';

// Menu actions for tag management
enum TagMenuAction {
  edit,
  delete,
  publish,
  update,
  share,
  metrics,
  unpublish,
  checkUpdates,
  sync,
  viewSource,
}

extension TagMenuActionInfo on TagMenuAction {
  IconData get icon {
    switch (this) {
      case TagMenuAction.edit:
        return Icons.edit_rounded;
      case TagMenuAction.delete:
        return Icons.delete_rounded;
      case TagMenuAction.publish:
        return Icons.upload_rounded;
      case TagMenuAction.update:
        return Icons.sync_rounded;
      case TagMenuAction.share:
        return Icons.share_rounded;
      case TagMenuAction.metrics:
        return Icons.analytics_rounded;
      case TagMenuAction.unpublish:
        return Icons.cloud_off_rounded;
      case TagMenuAction.checkUpdates:
        return Icons.refresh_rounded;
      case TagMenuAction.sync:
        return Icons.sync_rounded;
      case TagMenuAction.viewSource:
        return Icons.open_in_new_rounded;
    }
  }

  String l10nKey(BuildContext ctx) {
    switch (this) {
      case TagMenuAction.edit:
        return L10n.of(ctx).t8('Button.edit');
      case TagMenuAction.delete:
        return L10n.of(ctx).t8('Button.delete');
      case TagMenuAction.publish:
        return L10n.of(ctx).t8('Tag.publishCollection');
      case TagMenuAction.update:
        return L10n.of(ctx).t8('Tag.updateDeck');
      case TagMenuAction.share:
        return L10n.of(ctx).t8('Tag.shareLink');
      case TagMenuAction.metrics:
        return L10n.of(ctx).t8('Tag.viewMetrics');
      case TagMenuAction.unpublish:
        return L10n.of(ctx).t8('Tag.unpublishCollection');
      case TagMenuAction.checkUpdates:
        return L10n.of(ctx).t8('Tag.checkForUpdates');
      case TagMenuAction.sync:
        return L10n.of(ctx).t8('Tag.syncNow');
      case TagMenuAction.viewSource:
        return L10n.of(ctx).t8('Tag.viewSource');
    }
  }
}

/// Navigation endpoint for tag management
/// Creates a TagScreen
/// Screen for viewing and managing a list of tags
class TagsScreen extends StatefulWidget {
  const TagsScreen({super.key});

  @override
  State<TagsScreen> createState() => _TagsScreenState();
}

class _TagsScreenState extends State<TagsScreen> {
  Map<int, bool> _updateFlags = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkForUpdates();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: screenSize(context) != ScreenSize.small ? 16.0 : 0.0,
        title: Text(L10n.of(context).t8('Tags.title')),
        actions: [
          if (kIsWeb)
            IconButton(
              tooltip: L10n.of(context).t8('Tags.restore'),
              icon: const Icon(Icons.restore_from_trash_rounded),
              onPressed: () =>
                  BlocProvider.of<NavigationCubit>(context).go(TagBinPath()),
            ),
          const HelpButton('labels/'),
        ],
      ),
      body: content(context),
      drawer: screenSize(context) == ScreenSize.small ? NavDrawer() : null,
      floatingActionButton: _btnAddTag(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Future<void> _checkForUpdates() async {
    final authState = I<AuthBloc>().state;
    if (authState is! AccessRemote) return;

    final tagsState = context.read<TagsBloc>().state;
    if (tagsState is! EntitiesLoadSuccess<TagEntity>) return;

    final subscriptions =
        tagsState.items.where((t) => t.isFromSubscription && !t.deleted).toList();

    if (subscriptions.isEmpty) return;

    try {
      final flags = await I<SubscriptionService>().checkAllForUpdates(subscriptions);
      if (mounted) {
        setState(() {
          _updateFlags = flags;
        });
      }
    } catch (e) {
      // Silent fail - updates are optional
    }
  }

  Widget content(BuildContext ctx) {
    return BlocBuilder<TagsBloc, EntitiesState>(
      builder: (BuildContext ctx, EntitiesState state) {
        if (state is EntitiesLoadSuccess) {
          return Stack(children: [
            if (state.items.isEmpty) empty(ctx),
            listWidget(ctx, state.items as List<TagEntity>),
            if (state.isUpdating) const LoadingIndicator(),
          ]);
        }
        return const LoadingIndicator();
      },
    );
  }

  Widget listWidget(BuildContext ctx, List<TagEntity> tags) {
    return ValueListenableBuilder<Box>(
        valueListenable:
            I<Settings>().listenable(keys: [Settings.TIP_TAG_PUBLISH]),
        builder: (context, bx, wdg) {
          final tips = _tips(context);
          return ListView.builder(
            padding: const EdgeInsets.only(top: 0, bottom: 128),
            itemCount: tags.length + tips.length,
            itemBuilder: (ctx, i) {
              return i < tips.length
                  ? TipTile(tips[i])
                  : tagItem(ctx, tags[i - tips.length]);
            },
          );
        });
  }

  Widget empty(BuildContext ctx) {
    return const EmptyList(icon: Icons.label_rounded);
  }

  List<Tip> _tips(BuildContext ctx) {
    final s = I<Settings>();
    final tipIconColor = Theme.of(ctx).disabledColor;
    return [
      if ((s.getBool(Settings.TIP_TAG_PUBLISH) ?? true) &&
          I<AuthBloc>().state is AccessRemote)
        Tip(
            settingKey: Settings.TIP_TAG_PUBLISH,
            icon: Icon(Icons.public_rounded, color: tipIconColor),
            l10nKey: 'Decks.empty'),
    ];
  }

  Widget tagItem(BuildContext ctx, TagEntity tag) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.only(left: 8.0, right: 8.0),
          tileColor: Theme.of(ctx).colorScheme.surfaceContainerLowest,
          leading: TagBadge(
            tag: tag,
            hasUpdates: _updateFlags[tag.id] ?? false,
            onTap: () => _showEditDialog(ctx, tag),
          ),
          title: Text(tag.text),
          subtitle: _buildSubtitle(ctx, tag),
          trailing: _buildPopupMenu(ctx, tag),
          onTap: () => _showEditDialog(ctx, tag),
        ),
        const VerseDivider(),
      ],
    );
  }

  Widget _buildPopupMenu(BuildContext ctx, TagEntity tag) {
    return PopupMenuButton<TagMenuAction>(
      icon: const Icon(Icons.more_vert_rounded),
      tooltip: L10n.of(ctx).t8('Button.options'),
      onSelected: (action) => _handleMenuAction(ctx, tag, action),
      itemBuilder: (context) => _buildMenuItems(context, tag),
    );
  }

  List<PopupMenuEntry<TagMenuAction>> _buildMenuItems(
      BuildContext context, TagEntity tag) {
    final items = <PopupMenuEntry<TagMenuAction>>[];

    if (tag.isFromSubscription) {
      // Subscribed collection menu
      items.addAll([
        _buildMenuItem(context, TagMenuAction.edit),
        _buildMenuItem(context, TagMenuAction.delete),
        const PopupMenuDivider(),
        if (_updateFlags[tag.id] ?? false)
          _buildMenuItem(context, TagMenuAction.sync)
        else
          _buildMenuItem(context, TagMenuAction.checkUpdates),
        _buildMenuItem(context, TagMenuAction.viewSource),
      ]);
    } else if (tag.published) {
      // Published collection menu
      items.addAll([
        _buildMenuItem(context, TagMenuAction.edit),
        _buildMenuItem(context, TagMenuAction.delete),
        const PopupMenuDivider(),
        _buildMenuItem(context, TagMenuAction.update),
        _buildMenuItem(context, TagMenuAction.share),
        _buildMenuItem(context, TagMenuAction.metrics),
        const PopupMenuDivider(),
        _buildMenuItem(context, TagMenuAction.unpublish),
      ]);
    } else {
      // Unpublished collection menu
      items.addAll([
        _buildMenuItem(context, TagMenuAction.edit),
        _buildMenuItem(context, TagMenuAction.delete),
        const PopupMenuDivider(),
        _buildMenuItem(context, TagMenuAction.publish),
      ]);
    }

    return items;
  }

  PopupMenuItem<TagMenuAction> _buildMenuItem(
      BuildContext context, TagMenuAction action) {
    return PopupMenuItem<TagMenuAction>(
      value: action,
      child: Row(
        children: [
          Icon(action.icon, size: 20),
          const SizedBox(width: 12),
          Text(action.l10nKey(context)),
        ],
      ),
    );
  }

  Future<void> _handleMenuAction(
      BuildContext ctx, TagEntity tag, TagMenuAction action) async {
    switch (action) {
      case TagMenuAction.edit:
        await _showEditDialog(ctx, tag);
        break;
      case TagMenuAction.delete:
        await _showDeleteConfirmation(ctx, tag);
        break;
      case TagMenuAction.publish:
        await _showPublishDialog(ctx, tag);
        break;
      case TagMenuAction.update:
        await _showUpdateDeckDialog(ctx, tag);
        break;
      case TagMenuAction.share:
        _shareTag(ctx, tag);
        break;
      case TagMenuAction.metrics:
        _navigateToMetrics(ctx, tag);
        break;
      case TagMenuAction.unpublish:
        await _showUnpublishConfirmation(ctx, tag);
        break;
      case TagMenuAction.checkUpdates:
        await _checkTagForUpdates(ctx, tag);
        break;
      case TagMenuAction.sync:
        await _syncTag(ctx, tag);
        break;
      case TagMenuAction.viewSource:
        _navigateToSource(ctx, tag);
        break;
    }
  }

  Widget? _buildSubtitle(BuildContext ctx, TagEntity tag) {
    if (tag.isFromSubscription) {
      return Text(L10n.of(ctx).t8('Tag.subscribedCollection'));
    } else if (tag.published) {
      return Text(L10n.of(ctx).t8('Tag.publishedCollection'));
    } else {
      return Text(L10n.of(ctx).t8('Tag.unpublishedLabel'));
    }
  }

  // Action Handlers

  Future<void> _showEditDialog(BuildContext ctx, TagEntity tag) async {
    await showDialog<TagEntity>(
      context: ctx,
      builder: (BuildContext context) {
        final repository = RepositoryProvider.of<TagsRepository>(context);
        final tagsBloc = BlocProvider.of<TagsBloc>(context);

        return TagEditDialog(
          tag: tag,
          onSave: (ctx, tag) async {
            await repository.update(tag);
            tagsBloc.add(EntitiesUpdated<TagEntity>([tag], persist: false));
          },
        );
      },
    );
  }

  Future<void> _showDeleteConfirmation(BuildContext ctx, TagEntity tag) async {
    // Get verse count for delete dialog
    final versesState = context.read<VersesBloc>().state;
    int verseCount = 0;
    if (versesState is EntitiesLoadSuccess<VerseEntity>) {
      verseCount = versesState.items
          .where((v) => v.tags.containsKey(tag.id) && !v.deleted)
          .length;
    }

    final confirmed = await showTagDeleteConfirmation(
      context: ctx,
      tag: tag,
      verseCount: verseCount,
      publisherName: null, // TODO: Get from account/deck metadata
      subscriberCount: null, // TODO: Get from deck metadata
    );

    if (confirmed == true) {
      if (tag.isFromSubscription) {
        // Implicit unsubscribe (keeps verses by default)
        try {
          await I<SubscriptionService>().unsubscribe(tag.id, keepVerses: true);
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(content: Text('${L10n.of(ctx).t8('Error.general')}: $e')),
            );
          }
        }
      } else {
        final repository = RepositoryProvider.of<TagsRepository>(ctx);
        final tagsBloc = BlocProvider.of<TagsBloc>(ctx);
        final versesBloc = BlocProvider.of<VersesBloc>(ctx);

        final updatedTag = await repository.update(tag.copyWith(deleted: true));
        tagsBloc.add(EntitiesUpdated<TagEntity>([updatedTag], persist: false));
        versesBloc.add(TagDeleted(tag.id));
      }
    }
  }

  Future<void> _showPublishDialog(BuildContext ctx, TagEntity tag) async {
    final repository = I<DecksRepository>();
    await showDialog<DeckEntity>(
      context: ctx,
      builder: (context) => DeckPublishDialog(
        tagText: tag.text,
        deck: DeckEntity(id: tag.id, name: tag.text),
        onSave: (dialogCtx, deck) async {
          final tagsBloc = BlocProvider.of<TagsBloc>(ctx);
          final navigator = Navigator.of(dialogCtx);
          await repository.create(deck);
          tagsBloc.add(EntitiesUpdated<TagEntity>(
            [tag.copyWith(published: true)],
            persist: false,
          ));
          navigator.pop();
        },
        onDelete: (dialogCtx, deck) async {
          Navigator.pop(dialogCtx);
        },
      ),
    );
  }

  Future<void> _showUpdateDeckDialog(BuildContext ctx, TagEntity tag) async {
    final repository = I<DecksRepository>();
    final deck = await repository.read(tag.id);
    await showDialog<DeckEntity>(
      context: ctx,
      builder: (context) => DeckPublishDialog(
        tagText: tag.text,
        deck: deck,
        onSave: (dialogCtx, deck) async {
          await repository.update(deck);
          BlocProvider.of<TagsBloc>(ctx).add(EntitiesUpdated<TagEntity>(
            [tag.copyWith(published: true)],
            persist: false,
          ));
          Navigator.of(dialogCtx).pop();
        },
        onDelete: (dialogCtx, deck) async {
          await repository.delete(deck);
          BlocProvider.of<TagsBloc>(ctx).add(EntitiesUpdated<TagEntity>(
            [tag.copyWith(published: false)],
            persist: false,
          ));
          Navigator.of(dialogCtx).pop();
        },
      ),
    );
  }

  void _shareTag(BuildContext ctx, TagEntity tag) {
    final subject = '${L10n.of(ctx).t8('Collection.title')}: ${tag.text}';
    Share.share('$subject\n$WEB_URL/collections/${tag.id}');
  }

  void _navigateToMetrics(BuildContext ctx, TagEntity tag) {
    I<NavigationCubit>().go(CollectionDetailPath(id: tag.id));
  }

  Future<void> _showUnpublishConfirmation(BuildContext ctx, TagEntity tag) async {
    final confirmed = await showDialog<bool>(
      context: ctx,
      builder: (dialogCtx) => AlertDialog(
        title: Text(L10n.of(dialogCtx).t8('Deck.retract')),
        content: Text(L10n.of(dialogCtx).t8('Deck.retractConfirmation')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: Text(L10n.of(dialogCtx).t8('Button.cancel')),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogCtx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: Text(L10n.of(dialogCtx).t8('Deck.retract')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final repository = I<DecksRepository>();
      final deck = await repository.read(tag.id);
      if (deck != null) {
        await repository.delete(deck);
      }
      if (mounted) {
        BlocProvider.of<TagsBloc>(ctx).add(EntitiesUpdated<TagEntity>(
          [tag.copyWith(published: false)],
          persist: false,
        ));
      }
    }
  }

  Future<void> _checkTagForUpdates(BuildContext ctx, TagEntity tag) async {
    if (!tag.isFromSubscription) return;

    try {
      final hasUpdates = await I<SubscriptionService>().hasUpdates(tag.originId!);

      if (mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            content: Text(hasUpdates
                ? L10n.of(ctx).t8('Tag.updateAvailable')
                : L10n.of(ctx).t8('Tag.upToDate')),
          ),
        );

        // Update local flag if updates found
        if (hasUpdates) {
          setState(() {
            _updateFlags[tag.id] = true;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(content: Text('${L10n.of(ctx).t8('Error.general')}: $e')),
        );
      }
    }
  }

  Future<void> _syncTag(BuildContext ctx, TagEntity tag) async {
    if (!tag.isFromSubscription) return;

    try {
      final result = await I<SubscriptionService>().smartSync(tag.id);

      if (mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            content: Text(
              '${result.added} ${L10n.of(ctx).t8('Subscription.new')}, '
              '${result.updated} ${L10n.of(ctx).t8('Subscription.updated')}, '
              '${result.preserved} ${L10n.of(ctx).t8('Subscription.preserved')}',
            ),
          ),
        );

        // Clear update flag after successful sync
        setState(() {
          _updateFlags[tag.id] = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(content: Text('${L10n.of(ctx).t8('Error.general')}: $e')),
        );
      }
    }
  }

  void _navigateToSource(BuildContext ctx, TagEntity tag) {
    if (!tag.isFromSubscription) return;
    I<NavigationCubit>().go(CollectionDetailPath(id: tag.originId!));
  }

  Widget _btnAddTag(BuildContext ctx) {
    return FloatingActionButton(
      onPressed: () async {
        await showDialog<TagEntity>(
            context: ctx,
            builder: (BuildContext context) => TagEditDialog(
                  onSave: (context, tag) async {
                    await RepositoryProvider.of<TagsRepository>(ctx)
                        .create(tag);
                    BlocProvider.of<TagsBloc>(ctx)
                        .add(EntitiesAdded<TagEntity>([tag], persist: false));
                  },
                ));
      },
      backgroundColor: Theme.of(ctx).colorScheme.primaryFixed,
      tooltip: L10n.of(ctx).t8('Tag.add'),
      child: const Icon(
        Icons.add_rounded,
      ),
    );
  }
}
