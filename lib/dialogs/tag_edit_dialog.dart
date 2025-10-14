import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/paths/paths.dart';
import 'package:remem_me/services/subscription_service.dart';
import 'package:remem_me/widgets/form/form.dart';
import 'package:remem_me/widgets/loading_indicator.dart';
import 'package:remem_me/widgets/tag/tag_status_card.dart';
import 'package:repository/repository.dart';
import 'package:share_plus/share_plus.dart';

import 'deck_publish_dialog.dart';
import 'tag_delete_dialog.dart';

class TagEditDialog extends EntityForm<TagEntity> {
  final bool hasUpdates;
  final int? verseCount;
  final String? publisherName;
  final int? subscriberCount;

  const TagEditDialog({
    super.key,
    required super.onSave,
    super.onDelete,
    TagEntity? tag,
    this.hasUpdates = false,
    this.verseCount,
    this.publisherName,
    this.subscriberCount,
  }) : super(entity: tag, poppable: true);

  @override
  State<StatefulWidget> createState() {
    return _TagEditDialogState();
  }
}

/// Dialog for editing the name of a tag
class _TagEditDialogState extends EntityFormState<TagEntity, TagEditDialog> {
  String? _text;

  @override
  Widget build(BuildContext ctx) {
    return AlertDialog(
      title: _buildTitle(ctx),
      contentPadding: const EdgeInsets.all(12.0),
      content: SizedBox(
        width: double.minPositive,
        child: Stack(
          children: [
            Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_showStatusCard()) ...[
                      _buildStatusCard(ctx),
                      const SizedBox(height: 16),
                    ],
                    ...fields(ctx),
                  ],
                ),
              ),
            ),
            if (isUpdating) const Positioned.fill(child: LoadingIndicator()),
          ],
        ),
      ),
      actions: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (widget.onDelete != null)
              IconButton(
                tooltip: L10n.of(ctx).t8('Button.delete'),
                icon: const Icon(Icons.delete_rounded),
                onPressed: () => _confirmDelete(ctx),
              ),
            const Expanded(child: SizedBox.shrink()),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(L10n.of(ctx).t8('Button.cancel')),
            ),
            IconButton(
              tooltip: L10n.of(ctx).t8('Button.save'),
              icon: Icon(
                Icons.check_rounded,
                color: Theme.of(ctx).colorScheme.primary,
              ),
              onPressed: saveForm,
            )
          ],
        )
      ],
    );
  }

  Widget _buildTitle(BuildContext ctx) {
    final tag = widget.entity;
    final title = tag?.text ?? L10n.of(ctx).t8('Tag.new');
    final subtitle = _getSubtitle(ctx);

    if (subtitle == null) {
      return Text(title);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                color: Theme.of(ctx).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }

  String? _getSubtitle(BuildContext ctx) {
    final tag = widget.entity;
    if (tag == null) return null;

    final verseCount = widget.verseCount ?? 0;

    if (tag.isFromSubscription && widget.publisherName != null) {
      return '${L10n.of(ctx).t8('Tag.subscribedCollection')} • ${L10n.of(ctx).t8('Tag.by')} ${widget.publisherName}';
    } else if (tag.published && widget.subscriberCount != null) {
      return '${L10n.of(ctx).t8('Tag.publishedCollection')} • ${widget.subscriberCount} ${L10n.of(ctx).t8('Tag.subscribers')}';
    } else if (!tag.published && verseCount > 0) {
      return '${L10n.of(ctx).t8('Tag.unpublishedLabel')} • $verseCount ${L10n.of(ctx).t8('Tag.verses')}';
    }

    return null;
  }

  bool _showStatusCard() {
    final tag = widget.entity;
    if (tag == null) return false;

    final authState = I<AuthBloc>().state;
    return authState is AccessRemote;
  }

  Widget _buildStatusCard(BuildContext ctx) {
    return TagStatusCard(
      tag: widget.entity!,
      hasUpdates: widget.hasUpdates,
      onPublish: () => _handlePublish(ctx),
      onUpdate: () => _handleUpdateDeck(ctx),
      onShare: () => _handleShare(ctx),
      onMetrics: () => _handleMetrics(ctx),
      onUnpublish: () => _handleUnpublish(ctx),
      onCheck: () => _handleCheckUpdates(ctx),
      onSync: () => _handleSync(ctx),
      onViewSource: () => _handleViewSource(ctx),
      onDismiss: () => _handleDismiss(ctx),
    );
  }

  Future<void> _confirmDelete(BuildContext ctx) async {
    final tag = widget.entity;
    if (tag == null) return;

    final confirmed = await showTagDeleteConfirmation(
      context: ctx,
      tag: tag,
      verseCount: widget.verseCount ?? 0,
      publisherName: widget.publisherName,
      subscriberCount: widget.subscriberCount,
    );

    if (confirmed == true) {
      if (tag.isFromSubscription) {
        // Implicit unsubscribe (keeps verses by default)
        try {
          await I<SubscriptionService>().unsubscribe(tag.id, keepVerses: true);
          if (mounted) Navigator.of(ctx).pop();
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(content: Text('${L10n.of(ctx).t8('Error.general')}: $e')),
            );
          }
        }
      } else {
        deleteEntity();
      }
    }
  }

  // Action handlers
  Future<void> _handlePublish(BuildContext ctx) async {
    final tag = widget.entity;
    if (tag == null) return;

    final repository = RepositoryProvider.of<DecksRepository>(ctx);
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

  Future<void> _handleUpdateDeck(BuildContext ctx) async {
    final tag = widget.entity;
    if (tag == null) return;

    final repository = RepositoryProvider.of<DecksRepository>(ctx);
    final deck = await repository.read(tag.id);
    await showDialog<DeckEntity>(
      useRootNavigator: false,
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

  void _handleShare(BuildContext ctx) {
    final tag = widget.entity;
    if (tag == null) return;

    final subject = '${L10n.of(ctx).t8('Collection.title')}: ${tag.text}';
    Share.share('$subject\n$WEB_URL/collections/${tag.id}');
  }

  void _handleMetrics(BuildContext ctx) {
    final tag = widget.entity;
    if (tag == null) return;

    I<NavigationCubit>().go(CollectionDetailPath(id: tag.id));
    Navigator.of(ctx).pop(); // Close the dialog
  }

  Future<void> _handleUnpublish(BuildContext ctx) async {
    final tag = widget.entity;
    if (tag == null) return;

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

    if (confirmed == true && mounted) {
      final repository = RepositoryProvider.of<DecksRepository>(ctx);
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

  Future<void> _handleCheckUpdates(BuildContext ctx) async {
    final tag = widget.entity;
    if (tag == null || !tag.isFromSubscription) return;

    setState(() => isUpdating = true);
    try {
      final hasUpdates = await I<SubscriptionService>().hasUpdates(tag.originId!);
      setState(() => isUpdating = false);

      if (mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            content: Text(hasUpdates
                ? L10n.of(ctx).t8('Tag.updateAvailable')
                : L10n.of(ctx).t8('Tag.upToDate')),
          ),
        );
      }
    } catch (e) {
      setState(() => isUpdating = false);
      if (mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(content: Text('${L10n.of(ctx).t8('Error.general')}: $e')),
        );
      }
    }
  }

  Future<void> _handleSync(BuildContext ctx) async {
    final tag = widget.entity;
    if (tag == null || !tag.isFromSubscription) return;

    setState(() => isUpdating = true);
    try {
      final result = await I<SubscriptionService>().smartSync(tag.id);
      setState(() => isUpdating = false);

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
      }
    } catch (e) {
      setState(() => isUpdating = false);
      if (mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(content: Text('${L10n.of(ctx).t8('Error.general')}: $e')),
        );
      }
    }
  }

  void _handleViewSource(BuildContext ctx) {
    final tag = widget.entity;
    if (tag == null || !tag.isFromSubscription) return;

    I<NavigationCubit>().go(CollectionDetailPath(id: tag.originId!));
    Navigator.of(ctx).pop(); // Close the dialog
  }

  void _handleDismiss(BuildContext ctx) {
    Navigator.of(ctx).pop();
  }

  @override
  List<Widget> fields(BuildContext ctx) {
    return super.fields(ctx)
      ..addAll([
        StringInput(
          l10nKey: 'Tag.text',
          iconData: Icons.label_rounded,
          initialValue: widget.entity?.text,
          autofocus: widget.entity == null,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: Validators.compose([
            Validators.error<String?>(errors['text'], _text),
            Validators.required<String?>(ctx),
            Validators.maxLength(ctx, 200),
          ]),
          onSaved: (value) => _text = value,
          onFieldSubmitted: (_) => saveForm(),
        ),
      ]);
  }

  @override
  TagEntity createdEntity() {
    return TagEntity(_text!, accountId: I<CurrentAccount>().state!.id);
  }

  @override
  TagEntity updatedEntity() {
    return widget.entity!.copyWith(text: _text);
  }
}
