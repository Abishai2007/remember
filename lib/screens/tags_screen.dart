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
  unsubscribe,
  publish,
  update,
  share,
  metrics,
  unpublish,
  updateCollection,
  editDescription,
  viewSource,
}

extension TagMenuActionInfo on TagMenuAction {
  IconData get icon {
    switch (this) {
      case TagMenuAction.edit:
        return Icons.edit_rounded;
      case TagMenuAction.delete:
        return Icons.delete_rounded;
      case TagMenuAction.unsubscribe:
        return Icons.link_off_rounded;
      case TagMenuAction.publish:
        return Icons.public_rounded;
      case TagMenuAction.update:
        return Icons.edit_note_rounded;
      case TagMenuAction.share:
        return Icons.share_rounded;
      case TagMenuAction.metrics:
        return Icons.analytics_rounded;
      case TagMenuAction.unpublish:
        return Icons.public_off_rounded;
      case TagMenuAction.updateCollection:
        return Icons.sync_rounded;
      case TagMenuAction.editDescription:
        return Icons.description_rounded;
      case TagMenuAction.viewSource:
        return Icons.open_in_new_rounded;
    }
  }

  String l10nKey(BuildContext ctx) {
    switch (this) {
      case TagMenuAction.edit:
        return L10n.of(ctx).t8('Tag.editLabel');
      case TagMenuAction.delete:
        return L10n.of(ctx).t8('Button.delete');
      case TagMenuAction.unsubscribe:
        return L10n.of(ctx).t8('Tag.endSubscription');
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
      case TagMenuAction.updateCollection:
        return L10n.of(ctx).t8('Tag.updateCollection');
      case TagMenuAction.editDescription:
        return L10n.of(ctx).t8('Tag.editDescription');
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
  int? _selectedTagId;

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

  Widget content(BuildContext ctx) {
    return BlocBuilder<SubscriptionUpdatesBloc, SubscriptionUpdatesState>(
      builder: (context, updateState) {
        final updateFlags = updateState is SubscriptionUpdatesAvailable
            ? updateState.updateFlags
            : <int, bool>{};

        return BlocBuilder<TagsBloc, EntitiesState>(
          builder: (BuildContext ctx, EntitiesState state) {
            if (state is EntitiesLoadSuccess) {
              return Stack(children: [
                if (state.items.isEmpty) empty(ctx),
                listWidget(ctx, state.items as List<TagEntity>, updateFlags),
                if (state.isUpdating) const LoadingIndicator(),
              ]);
            }
            return const LoadingIndicator();
          },
        );
      },
    );
  }

  Widget listWidget(BuildContext ctx, List<TagEntity> tags, Map<int, bool> updateFlags) {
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
                  : tagItem(ctx, tags[i - tips.length], updateFlags);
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

  Widget tagItem(BuildContext ctx, TagEntity tag, Map<int, bool> updateFlags) {
    return Column(
      children: [
        Builder(
          builder: (context) => ListTile(
            contentPadding: const EdgeInsets.only(left: 8.0, right: 8.0),
            tileColor: _selectedTagId == tag.id
                ? Theme.of(ctx).colorScheme.surfaceContainerHigh
                : Theme.of(ctx).colorScheme.surfaceContainerLowest,
            leading: TagBadge(
              tag: tag,
              hasUpdates: updateFlags[tag.id] ?? false,
              onTap: () => _showEditDialog(ctx, tag),
            ),
            title: Text(tag.text),
            subtitle: _buildSubtitle(ctx, tag),
            onTap: () => _showContextMenu(context, tag, updateFlags),
          ),
        ),
        const VerseDivider(),
      ],
    );
  }

  Future<void> _showContextMenu(BuildContext ctx, TagEntity tag, Map<int, bool> updateFlags) async {
    setState(() => _selectedTagId = tag.id);

    final RenderBox? overlay =
        Overlay.of(ctx).context.findRenderObject() as RenderBox?;
    final RenderBox? renderBox = ctx.findRenderObject() as RenderBox?;

    if (overlay == null || renderBox == null) {
      setState(() => _selectedTagId = null);
      return;
    }

    final Offset position =
        renderBox.localToGlobal(Offset.zero, ancestor: overlay);
    final Size size = renderBox.size;

    final selected = await showMenu<TagMenuAction>(
      context: ctx,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy + size.height / 2,
        position.dx + size.width,
        position.dy + size.height,
      ),
      constraints: const BoxConstraints(minWidth: 200),
      items: _buildMenuItems(ctx, tag, updateFlags),
    );

    if (mounted) {
      setState(() => _selectedTagId = null);
      if (selected != null) {
        await _handleMenuAction(ctx, tag, selected);
      }
    }
  }

  List<PopupMenuEntry<TagMenuAction>> _buildMenuItems(
      BuildContext context, TagEntity tag, Map<int, bool> updateFlags) {
    final items = <PopupMenuEntry<TagMenuAction>>[];

    if (tag.isFromSubscription) {
      // Subscribed collection menu
      items.addAll([
        _buildMenuItem(context, TagMenuAction.edit),
        _buildMenuItem(context, TagMenuAction.unsubscribe),
        const PopupMenuDivider(),
        if (updateFlags[tag.id] ?? false)
          _buildMenuItem(context, TagMenuAction.updateCollection),
        _buildMenuItem(context, TagMenuAction.viewSource),
      ]);
    } else if (tag.published) {
      // Published collection menu - no delete option, must unpublish first
      items.addAll([
        _buildMenuItem(context, TagMenuAction.edit),
        const PopupMenuDivider(),
        _buildMenuItem(context, TagMenuAction.update),
        _buildMenuItem(context, TagMenuAction.share),
        _buildMenuItem(context, TagMenuAction.viewSource),
        const PopupMenuDivider(),
        _buildMenuItem(context, TagMenuAction.unpublish),
      ]);
    } else {
      // Unpublished/local label menu
      items.addAll([
        _buildMenuItem(context, TagMenuAction.edit),
        _buildMenuItem(context, TagMenuAction.delete),
        if (I<AuthBloc>().state is AccessRemote) ...[
          const PopupMenuDivider(),
          _buildMenuItem(context, TagMenuAction.publish),
        ],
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
          Icon(
            action.icon,
            size: 20,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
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
      case TagMenuAction.unsubscribe:
        await _showUnsubscribeConfirmation(ctx, tag);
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
      case TagMenuAction.updateCollection:
        await _syncTag(ctx, tag);
        break;
      case TagMenuAction.editDescription:
        await _showEditCollectionDialog(ctx, tag);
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
    } else if (I<AuthBloc>().state is AccessRemote) {
      return Text(L10n.of(ctx).t8('Tag.unpublishedLabel'));
    } else {
      return null;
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
    );

    if (confirmed == true) {
      if (tag.isFromSubscription) {
        // Implicit unsubscribe (keeps verses by default)
        try {
          await I<SubscriptionService>().unsubscribe(tag.id, keepVerses: true);
        } on MessageException catch (e) {
          if (mounted) {
            I<MessageService>().warn(e.messages['messages']!.join('\n'));
          }
        } catch (e) {
          if (mounted) {
            I<MessageService>().warn(L10n.of(ctx).t8('Error.general'));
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

  Future<void> _showUnsubscribeConfirmation(BuildContext ctx, TagEntity tag) async {
    // Get verse count for unsubscribe dialog
    final versesState = context.read<VersesBloc>().state;
    int verseCount = 0;
    if (versesState is EntitiesLoadSuccess<VerseEntity>) {
      verseCount = versesState.items
          .where((v) => v.tags.containsKey(tag.id) && !v.deleted)
          .length;
    }

    final confirmed = await showUnsubscribeConfirmation(
      context: ctx,
      tag: tag,
      verseCount: verseCount,
    );

    if (confirmed == true) {
      try {
        await I<SubscriptionService>().unsubscribe(tag.id, keepVerses: true);
      } on MessageException catch (e) {
        if (mounted) {
          I<MessageService>().warn(e.messages['messages']!.join('\n'));
        }
      } catch (e) {
        if (mounted) {
          I<MessageService>().warn(L10n.of(ctx).t8('Error.general'));
        }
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

  Future<void> _showEditCollectionDialog(
      BuildContext ctx, TagEntity tag) async {
    if (!tag.isFromSubscription || tag.originId == null) return;

    final repository = I<DecksRepository>();
    try {
      final deck = await repository.read(tag.originId!);
      if (deck == null) {
        if (mounted) {
          I<MessageService>().warn(L10n.of(ctx).t8('Error.notFound'));
        }
        return;
      }

      await showDialog<DeckEntity>(
        context: ctx,
        builder: (context) => DeckPublishDialog(
          tagText: tag.text,
          deck: deck,
          onSave: (dialogCtx, updatedDeck) async {
            // For subscribed collections, we only view the deck info
            // Saving is disabled in the dialog for read-only mode
            Navigator.of(dialogCtx).pop();
          },
          onDelete: null, // No delete option for subscribed collections
        ),
      );
    } on MessageException catch (e) {
      if (mounted) {
        I<MessageService>().warn(e.messages['messages']!.join('\n'));
      }
    } catch (e) {
      if (mounted) {
        I<MessageService>().warn(L10n.of(ctx).t8('Error.general'));
      }
    }
  }

  void _shareTag(BuildContext ctx, TagEntity tag) {
    final subject = '${L10n.of(ctx).t8('Collection.title')}: ${tag.text}';
    SharePlus.instance.share(ShareParams(
        text: '$subject\n$WEB_URL/collections/${tag.id}'));
  }

  void _navigateToMetrics(BuildContext ctx, TagEntity tag) {
    I<NavigationCubit>().go(CollectionMetricsPath(id: tag.id));
  }

  Future<void> _showUnpublishConfirmation(
      BuildContext ctx, TagEntity tag) async {
    ConfirmDialog(
      titleL10nKey: 'Deck.retract',
      confirmL10nKey: 'Deck.retract',
      summaryL10nKey: 'Deck.retractWarning',
      onConfirm: () async {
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
      },
    ).show(ctx);
  }

  Future<void> _syncTag(BuildContext ctx, TagEntity tag) async {
    if (!tag.isFromSubscription) return;

    try {
      final result = await I<SubscriptionService>().smartSync(tag.id);

      if (mounted) {
        I<MessageService>().info(
          '${result.added} ${L10n.of(ctx).t8('Subscription.new')}, '
          '${result.updated} ${L10n.of(ctx).t8('Subscription.updated')}, '
          '${result.preserved} ${L10n.of(ctx).t8('Subscription.preserved')}',
        );

        // Clear update flag for this specific tag (no API call needed)
        I<SubscriptionUpdatesBloc>().add(SubscriptionUpdatesClearedForTag(tag.id));
      }
    } on MessageException catch (e) {
      if (mounted) {
        I<MessageService>().warn(e.messages['messages']!.join('\n'));
      }
    } catch (e) {
      if (mounted) {
        I<MessageService>().warn(L10n.of(ctx).t8('Error.general'));
      }
    }
  }

  void _navigateToSource(BuildContext ctx, TagEntity tag) {
    final collectionId = tag.isFromSubscription ? tag.originId! : tag.id;
    I<NavigationCubit>()
        .go(CollectionDetailPath(id: collectionId, parent: TagsPath()));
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
