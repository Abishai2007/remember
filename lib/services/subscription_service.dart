import 'package:app_core/app_core.dart';
import 'package:collection/collection.dart';
import 'package:remem_me/blocs/accounts/accounts_bloc.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/blocs/entities/entities_event.dart';
import 'package:remem_me/blocs/entities/entities_state.dart';
import 'package:remem_me/blocs/tags/tags_bloc.dart';
import 'package:remem_me/blocs/undo/undo_bloc.dart';
import 'package:remem_me/blocs/undo/undo_event.dart';
import 'package:remem_me/blocs/verses/verses_bloc.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/collection_service.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

/// Service for managing collection subscriptions client-side with automatic smart sync.
///
/// This service enables users to subscribe to published collections and receive
/// automatic updates while preserving their customizations. The smart sync logic
/// automatically adds new verses, updates non-customized verses, and preserves
/// verses that users have edited.
///
/// Key features:
/// - Lightweight update detection via timestamp comparison
/// - Automatic smart sync with customization preservation
/// - Batch metadata checking for efficient update detection
class SubscriptionService {
  // Lazy initialization to avoid accessing repos before they're registered
  CollectionService get _collectionService => I<CollectionService>();
  EntitiesRepository<TagEntity> get _tagRepo => I<EntitiesRepository<TagEntity>>();
  CurrentAccount get _currentAccount => I<CurrentAccount>();
  TagsBloc get _tagsBloc => I<TagsBloc>();
  VersesBloc get _versesBloc => I<VersesBloc>();
  AccountsBloc get _accountsBloc => I<AccountsBloc>();
  UndoBloc get _undoBloc => I<UndoBloc>();

  /// Get a specific tag by ID from BLoC state (following TaggedVersesBloc pattern).
  TagEntity? _getTag(int tagId) {
    final state = _tagsBloc.state;
    if (state is! EntitiesLoadSuccess<TagEntity>) return null;
    return state.items.firstWhereOrNull((t) => t.id == tagId);
  }

  /// Get all verses for a specific tag from BLoC state.
  /// Returns VerseEntity objects (Verse extends VerseEntity so cast is safe).
  List<VerseEntity> _getVersesForTag(int tagId, int accountId) {
    final state = _versesBloc.state;
    if (state is! EntitiesLoadSuccess<Verse>) return [];
    return state.items
        .where((v) =>
            v.tags.containsKey(tagId) &&
            v.accountId == accountId &&
            !v.deleted)
        .cast<VerseEntity>()
        .toList();
  }

  /// Get all subscribed tags (tags with originId) for an account from BLoC state.
  List<TagEntity> _getSubscriptions(int accountId) {
    final state = _tagsBloc.state;
    if (state is! EntitiesLoadSuccess<TagEntity>) return [];
    return state.items
        .where((t) =>
            t.accountId == accountId && t.isFromSubscription && !t.deleted)
        .toList();
  }

  /// Waits for tags BLoC to reach loaded or failed state.
  /// Throws MessageException if load fails.
  Future<void> _waitForTagsLoad() async {
    await _tagsBloc.stream
        .startWith(_tagsBloc.state)
        .firstWhere((state) =>
            state is EntitiesLoadSuccess<TagEntity> ||
            state is EntitiesLoadFailure<TagEntity>);

    if (_tagsBloc.state is EntitiesLoadFailure<TagEntity>) {
      throw MessageException({
        'messages': [L10n.current.t8('Subscription.notFound')]
      });
    }
  }

  /// Creates a subscription to a published collection.
  ///
  /// Fetches the collection from the backend, creates a local TagEntity and
  /// VerseEntity list with origin FKs, and sets originRefreshed to mark them
  /// as publisher-controlled.
  ///
  /// Throws [FetchException] if the collection cannot be fetched.
  /// Throws [Exception] if already subscribed to this collection.
  Future<SubscriptionResult> subscribe(int deckId) async {
    final account = _currentAccount.state;
    if (account == null) {
      throw MessageException({
        'messages': [L10n.current.t8('Subscription.notFound')]
      });
    }

    // Check if already subscribed
    if (isSubscribed(deckId)) {
      throw MessageException({
        'messages': [L10n.current.t8('Subscription.alreadySubscribed')]
      });
    }

    // 1. Fetch collection from public API
    final collection = await _collectionService.fetchCollection(deckId);

    if (collection.verses.isEmpty) {
      throw MessageException({
        'messages': [L10n.current.t8('Subscription.emptyCollection')]
      });
    }

    // 2. Create and persist tag to get assigned ID
    final now = DateTime.now().millisecondsSinceEpoch;
    final tag = TagEntity(
      collection.label,
      accountId: account.id,
      originId: collection.id,
      originRefreshed: now, // Publisher controls
    );
    final persistedTag = await _tagRepo.create(tag);

    // Notify BLoC with persisted tag (persist: false since already persisted)
    _tagsBloc.add(EntitiesAdded<TagEntity>([persistedTag], persist: false));

    // 3. Create verses locally with origin FKs (now using persistedTag.id)
    final verses = collection.verses
        .map((verse) => VerseEntity(
              verse.reference,
              verse.passage,
              source: verse.source,
              topic: verse.topic,
              image: verse.image,
              accountId: account.id,
              originId: verse.id,
              originRefreshed: now, // Publisher controls
              tags: {persistedTag.id: persistedTag.text},
            ))
        .toList();

    if (verses.isNotEmpty) {
      _versesBloc.add(EntitiesAdded<VerseEntity>(verses));
    }

    // 4. Track in account.importedDecks (for download counting)
    if (!account.importedDecks.contains(deckId)) {
      final updatedAccount = account.copyWith(importedDecks: <int>[
        ...account.importedDecks,
        deckId,
      ]);
      _accountsBloc.add(EntitiesUpdated<AccountEntity>([updatedAccount]));
    }

    // 5. Add undo action
    _undoBloc.add(UndoAdded([
      Undo(EntityAction.create, <TagEntity>[persistedTag]),
      if (verses.isNotEmpty) Undo(EntityAction.create, verses),
      Undo(EntityAction.update, <AccountEntity>[account]),
    ]));

    return SubscriptionResult(
      tagId: persistedTag.id,
      versesAdded: verses.length,
      message: 'Subscribed to ${collection.name}',
    );
  }

  /// Performs smart sync on a subscribed collection.
  ///
  /// Fetches the latest collection from the backend and automatically:
  /// - Adds new verses that don't exist locally
  /// - Updates verses where isSubscriptionControlled == true (originRefreshed != null)
  /// - Preserves verses where isSubscriptionControlled == false (user customized)
  /// - Soft-deletes verses removed by publisher (if still controlled)
  ///
  /// Returns [SyncResult] with counts of added, updated, preserved, and deleted verses.
  ///
  /// Throws [Exception] if the tag is not a subscription.
  /// Throws [FetchException] if the collection cannot be fetched.
  Future<SyncResult> smartSync(int tagId) async {
    await _waitForTagsLoad();

    final tag = _getTag(tagId);
    if (tag == null) {
      throw MessageException({
        'messages': [L10n.current.t8('Subscription.notFound')]
      });
    }
    if (!tag.isFromSubscription) {
      throw MessageException({
        'messages': [L10n.current.t8('Subscription.notFound')]
      });
    }

    // Fetch latest collection
    final remote = await _collectionService.fetchCollection(tag.originId!);

    // Get local verses for this tag
    final local = _getVersesForTag(tagId, tag.accountId!);

    // Build origin map for quick lookup
    final localByOrigin = <int, VerseEntity>{
      for (var v in local.where((v) => v.originId != null))
        v.originId!: v
    };

    final now = DateTime.now().millisecondsSinceEpoch;

    // Collect verses for batched BLoC events
    final List<VerseEntity> newVerses = [];
    final List<VerseEntity> updatedVerses = [];
    final List<VerseEntity> deletedVerses = [];
    // Store original verses for undo (before modification)
    final List<VerseEntity> originalUpdatedVerses = [];
    final List<VerseEntity> originalDeletedVerses = [];
    int preserved = 0;

    // Process remote verses
    for (final remoteVerse in remote.verses) {
      final localVerse = localByOrigin[remoteVerse.id];

      if (localVerse == null) {
        // NEW VERSE - add it
        newVerses.add(VerseEntity(
          remoteVerse.reference,
          remoteVerse.passage,
          source: remoteVerse.source,
          topic: remoteVerse.topic,
          image: remoteVerse.image,
          accountId: tag.accountId,
          originId: remoteVerse.id,
          originRefreshed: now, // Publisher controls
          tags: {tagId: tag.text},
        ));
      } else if (localVerse.isSubscriptionControlled) {
        // UPDATABLE - publisher still controls (originRefreshed != null)
        // Only update if publisher modified the verse after our last sync
        if (remoteVerse.modified > localVerse.originRefreshed!) {
          originalUpdatedVerses.add(localVerse); // Store original for undo
          updatedVerses.add(localVerse.copyWith(
            reference: remoteVerse.reference,
            passage: remoteVerse.passage,
            source: remoteVerse.source,
            topic: remoteVerse.topic,
            image: remoteVerse.image,
            originRefreshed: now, // Update timestamp
          ));
        } else {
          // No changes from publisher since last sync
          preserved++;
        }
      } else {
        // USER CUSTOMIZED (originRefreshed == null) - skip update, preserve user's work
        preserved++;
      }
    }

    // Handle deleted verses (removed from publisher's collection)
    final remoteIds = remote.verses.map((v) => v.id).toSet();
    for (final localVerse in local) {
      if (localVerse.originId != null &&
          !remoteIds.contains(localVerse.originId) &&
          localVerse.isSubscriptionControlled) {
        // Publisher removed it, user hasn't customized - soft delete
        originalDeletedVerses.add(localVerse); // Store original for undo
        deletedVerses.add(localVerse.copyWith(deleted: true));
      }
    }

    // Emit BLoC events for verses (BLoC handles persistence)
    if (newVerses.isNotEmpty) {
      _versesBloc.add(EntitiesAdded<VerseEntity>(newVerses));
    }
    if (updatedVerses.isNotEmpty) {
      _versesBloc.add(EntitiesUpdated<VerseEntity>(updatedVerses));
    }
    if (deletedVerses.isNotEmpty) {
      _versesBloc.add(EntitiesUpdated<VerseEntity>(deletedVerses));
    }

    // Update tag's refresh timestamp and text if collection metadata changed
    final updatedTag = tag.isSubscriptionControlled &&
                       remote.modified > tag.originRefreshed! &&
                       tag.text != remote.label
        ? tag.copyWith(text: remote.label, originRefreshed: now)
        : tag.copyWith(originRefreshed: now);
    _tagsBloc.add(EntitiesUpdated<TagEntity>([updatedTag]));

    // Add undo action (reverse order: tag first, then verses)
    // Use original verses (before modification) so undo restores previous state
    _undoBloc.add(UndoAdded([
      Undo(EntityAction.update, <TagEntity>[tag]),
      if (originalDeletedVerses.isNotEmpty)
        Undo(EntityAction.update, originalDeletedVerses),
      if (originalUpdatedVerses.isNotEmpty)
        Undo(EntityAction.update, originalUpdatedVerses),
      if (newVerses.isNotEmpty) Undo(EntityAction.create, newVerses),
    ]));

    return SyncResult(
      added: newVerses.length,
      updated: updatedVerses.length,
      preserved: preserved,
      deleted: deletedVerses.length,
    );
  }

  /// Checks if a subscribed collection has updates available.
  ///
  /// Uses simple timestamp comparison: returns true if the remote collection's
  /// modified timestamp is newer than the local tag's originRefreshed timestamp.
  ///
  /// This is a lightweight check that doesn't fetch the collection itself.
  ///
  /// Throws [Exception] if the tag is not a subscription.
  /// Throws [FetchException] if metadata cannot be fetched.
  Future<bool> hasUpdates(int tagId) async {
    await _waitForTagsLoad();

    final tag = _getTag(tagId);
    if (tag == null) {
      throw MessageException({
        'messages': [L10n.current.t8('Subscription.notFound')]
      });
    }
    if (!tag.isFromSubscription) {
      throw MessageException({
        'messages': [L10n.current.t8('Subscription.notFound')]
      });
    }

    final metadata = await _collectionService.getMetadata([tag.originId!]);
    final deckMetadata = metadata[tag.originId.toString()];

    if (deckMetadata == null) {
      // Collection was deleted or unpublished
      return false;
    }

    final remoteModified = deckMetadata['modified'] as int?;
    if (remoteModified == null) {
      return false;
    }

    return remoteModified > (tag.originRefreshed ?? 0);
  }

  /// Batch check for updates on multiple subscriptions.
  ///
  /// Makes API calls in batches of 100 to check all subscriptions efficiently.
  /// Returns a map of tagId → hasUpdates.
  ///
  /// This is much more efficient than calling hasUpdates() for each subscription.
  ///
  /// Throws [FetchException] if metadata cannot be fetched.
  Future<Map<int, bool>> checkAllForUpdates(List<TagEntity> tags) async {
    final subscriptionTags = tags.where((t) => t.isFromSubscription).toList();

    if (subscriptionTags.isEmpty) {
      return {};
    }

    final Map<int, bool> results = {};

    // Process in batches of 100 to respect API limit
    for (int i = 0; i < subscriptionTags.length; i += 100) {
      final batch = subscriptionTags.skip(i).take(100).toList();
      final deckIds = batch.map((t) => t.originId!).toList();
      final metadata = await _collectionService.getMetadata(deckIds);

      // Process each tag in this batch
      for (var tag in batch) {
        final deckMetadata = metadata[tag.originId.toString()];
        if (deckMetadata == null) {
          // Collection was deleted or unpublished
          results[tag.id] = false;
        } else {
          final remoteModified = deckMetadata['modified'] as int?;
          if (remoteModified == null) {
            results[tag.id] = false;
          } else {
            results[tag.id] = remoteModified > (tag.originRefreshed ?? 0);
          }
        }
      }
    }

    return results;
  }

  /// Unsubscribes from a collection.
  ///
  /// If keepVerses is true, removes origin FKs but keeps the verses.
  /// If keepVerses is false, soft-deletes the tag and all verses.
  ///
  /// Throws [Exception] if the tag is not a subscription.
  Future<void> unsubscribe(int tagId, {bool keepVerses = true}) async {
    await _waitForTagsLoad();

    final tag = _getTag(tagId);
    if (tag == null) {
      throw MessageException({
        'messages': [L10n.current.t8('Subscription.notFound')]
      });
    }
    if (!tag.isFromSubscription) {
      throw MessageException({
        'messages': [L10n.current.t8('Subscription.notFound')]
      });
    }

    if (keepVerses) {
      // Remove origin FKs from tag and verses
      final updatedTag = tag.copyWith(
        nullValues: ['originId', 'originRefreshed'],
      );
      _tagsBloc.add(EntitiesUpdated<TagEntity>([updatedTag]));

      // Update verses to remove origin FKs
      final allVerses = _getVersesForTag(tagId, tag.accountId!);
      final updatedVerses = allVerses
          .where((v) => v.originId != null)
          .map((v) => v.copyWith(nullValues: ['originId', 'originRefreshed']))
          .toList();

      if (updatedVerses.isNotEmpty) {
        _versesBloc.add(EntitiesUpdated<VerseEntity>(updatedVerses));
      }

      // Add undo action (store original verses with originId before update)
      final originalVerses =
          allVerses.where((v) => v.originId != null).toList();
      _undoBloc.add(UndoAdded([
        Undo(EntityAction.update, <TagEntity>[tag]),
        if (originalVerses.isNotEmpty)
          Undo(EntityAction.update, originalVerses),
      ]));
    } else {
      // Soft delete tag and all verses
      final deletedTag = tag.copyWith(deleted: true);
      _tagsBloc.add(EntitiesUpdated<TagEntity>([deletedTag]));

      final allVerses = _getVersesForTag(tagId, tag.accountId!);
      final deletedVerses = allVerses
          .map((v) => v.copyWith(deleted: true))
          .toList();

      if (deletedVerses.isNotEmpty) {
        _versesBloc.add(EntitiesUpdated<VerseEntity>(deletedVerses));
      }

      // Add undo action (store original non-deleted verses)
      _undoBloc.add(UndoAdded([
        Undo(EntityAction.update, <TagEntity>[tag]),
        if (allVerses.isNotEmpty)
          Undo(EntityAction.update, allVerses),
      ]));
    }
  }

  /// Gets all subscriptions for the current account.
  ///
  /// Returns a list of TagEntity where originId is not null.
  List<TagEntity> getSubscriptions() {
    final account = _currentAccount.state;
    if (account == null) {
      return [];
    }

    return _getSubscriptions(account.id);
  }

  /// Checks if the current account is subscribed to a specific deck.
  ///
  /// Returns true if any non-deleted tag has originId matching the deckId.
  bool isSubscribed(int deckId) {
    final subscriptions = getSubscriptions();
    return subscriptions.any((t) => t.originId == deckId);
  }

  /// Marks a verse as user-customized by setting originRefreshed to null.
  ///
  /// This prevents the verse from being automatically updated during smart sync.
  /// Should be called when a user edits a subscribed verse.
  Future<void> onUserEdit(VerseEntity verse) async {
    if (!verse.isFromSubscription) {
      // Not a subscription verse, no action needed
      return;
    }

    final updatedVerse = verse.copyWith(
      nullValues: ['originRefreshed'],
    );

    _versesBloc.add(EntitiesUpdated<VerseEntity>([updatedVerse]));
  }
}
