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

import '../models/tip.dart';
import '../paths/paths.dart';
import '../util/build_context.dart';
import '../widgets/widgets.dart';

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
          contentPadding: const EdgeInsets.only(left: 8.0),
          tileColor: Theme.of(ctx).colorScheme.surfaceContainerLowest,
          splashColor: Theme.of(ctx).colorScheme.surfaceContainerHigh,
          horizontalTitleGap: 8.0,
          leading: TagBadge(
            tag: tag,
            hasUpdates: _updateFlags[tag.id] ?? false,
            onTap: () => _showEditDialog(ctx, tag),
          ),
          title: _tagTitle(ctx, tag),
          onTap: () async => _showEditDialog(ctx, tag),
          trailing: I<AuthBloc>().state is AccessRemote
              ? IntrinsicWidth(
                  child: Row(
                    children: [
                      _btnViewCollection(ctx, tag),
                    ],
                  ),
                )
              : null,
        ),
        const VerseDivider(),
      ],
    );
  }

  Tooltip _tagTitle(BuildContext ctx, TagEntity tag) {
    return Tooltip(
        message:
            '${L10n.of(ctx).t8('Button.edit')}/${L10n.of(ctx).t8('Button.delete')}',
        child: Text(tag.text));
  }

  Widget _btnViewCollection(BuildContext ctx, TagEntity tag) {
    return SizedBox(
        width: kMinInteractiveDimension,
        child: tag.published
            ? IconButton(
                tooltip: L10n.of(ctx).t8('Deck.preview'),
                icon: const Icon(Icons.preview_rounded),
                onPressed: () => I<NavigationCubit>()
                    .go(CollectionDetailPath(id: tag.id, parent: TagsPath())))
            : null);
  }

  // Removed _btnPublishTag, _btnDeleteTag, _btnEditTag
  // These are now handled by TagBadge and TagEditDialog

  Future<void> _showEditDialog(BuildContext ctx, TagEntity tag) async {
    await showDialog<TagEntity>(
      context: ctx,
      builder: (BuildContext context) {
        final repository = RepositoryProvider.of<TagsRepository>(context);
        final tagsBloc = BlocProvider.of<TagsBloc>(context);
        final versesBloc = BlocProvider.of<VersesBloc>(ctx);

        // Get verse count for this tag
        final versesState = context.read<VersesBloc>().state;
        int verseCount = 0;
        if (versesState is EntitiesLoadSuccess<VerseEntity>) {
          verseCount = versesState.items
              .where((v) => v.tags.containsKey(tag.id) && !v.deleted)
              .length;
        }

        return TagEditDialog(
          tag: tag,
          hasUpdates: _updateFlags[tag.id] ?? false,
          verseCount: verseCount,
          publisherName: null, // TODO: Get from account/deck metadata
          subscriberCount: null, // TODO: Get from deck metadata
          onSave: (ctx, tag) async {
            await repository.update(tag);
            tagsBloc.add(EntitiesUpdated<TagEntity>([tag], persist: false));
          },
          onDelete: (ctx, tag) async {
            tag = await repository.update(tag.copyWith(deleted: true));
            tagsBloc.add(EntitiesUpdated<TagEntity>([tag], persist: false));
            versesBloc.add(TagDeleted(tag.id));
          },
        );
      },
    );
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
