import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/collection_service.dart';
import 'package:remem_me/services/replication_service.dart';
import 'package:repository/repository.dart';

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
/// - Offline-first with replication sync
/// - Batch metadata checking for efficient update detection
class SubscriptionService {
  static SubscriptionService? _instance;
  late CollectionService _collectionService;
  late EntitiesRepository<TagEntity> _tagRepo;
  late EntitiesRepository<VerseEntity> _verseRepo;
  late ReplicationService _replicationService;
  late CurrentAccount _currentAccount;

  factory SubscriptionService() {
    _instance ??= SubscriptionService._internal();
    return _instance!;
  }

  /// Reset singleton instance (for testing only)
  @visibleForTesting
  static void resetInstance() {
    _instance = null;
  }

  SubscriptionService._internal() {
    _collectionService = I<CollectionService>();
    _tagRepo = I<EntitiesRepository<TagEntity>>();
    _verseRepo = I<EntitiesRepository<VerseEntity>>();
    _replicationService = I.isRegistered<ReplicationService>()
        ? I<ReplicationService>()
        : ReplicationService();
    _currentAccount = I<CurrentAccount>();
  }

  /// Creates a subscription to a published collection.
  ///
  /// Fetches the collection from the backend, creates a local TagEntity and
  /// VerseEntity list with origin FKs, and sets originRefreshed to mark them
  /// as publisher-controlled. All changes are synced via replication.
  ///
  /// Throws [FetchException] if the collection cannot be fetched.
  /// Throws [Exception] if already subscribed to this collection.
  Future<SubscriptionResult> subscribe(int deckId) async {
    final account = _currentAccount.state;
    if (account == null) {
      throw Exception('No account available for subscription');
    }

    // Check if already subscribed
    final existingSubscription = await isSubscribed(deckId);
    if (existingSubscription) {
      throw Exception('Already subscribed to collection $deckId');
    }

    // 1. Fetch collection from public API
    final collection = await _collectionService.fetchCollection(deckId);

    // 2. Create tag locally with origin FK
    final now = DateTime.now().millisecondsSinceEpoch;
    final tag = TagEntity(
      collection.label,
      accountId: account.id,
      originId: collection.id,
      originRefreshed: now, // Publisher controls
    );
    await _tagRepo.create(tag);

    // 3. Create verses locally with origin FKs
    final verses = collection.verses
        .map((verse) => VerseEntity(
              verse.reference,
              verse.passage,
              source: verse.source,
              topic: verse.topic,
              image: verse.image,
              commit: verse.commit,
              review: verse.review,
              level: verse.level,
              shared: verse.shared,
              accountId: account.id,
              originId: verse.id,
              originRefreshed: now, // Publisher controls
              tags: {tag.id: tag.text},
            ))
        .toList();

    if (verses.isNotEmpty) {
      await _verseRepo.createList(verses);
    }

    // 4. Sync to backend via existing replication
    await _replicationService.replicate();

    return SubscriptionResult(
      tagId: tag.id,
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
    final tag = await _tagRepo.read(tagId);
    if (tag == null) {
      throw Exception('Tag $tagId not found');
    }
    if (!tag.isFromSubscription) {
      throw Exception('Tag $tagId is not a subscription');
    }

    // Fetch latest collection
    final remote = await _collectionService.fetchCollection(tag.originId!);

    // Get local verses for this tag
    final allLocal = await _verseRepo.readList(accountId: tag.accountId);
    final local =
        allLocal.where((v) => v.tags.containsKey(tagId) && !v.deleted).toList();

    // Build origin map for quick lookup
    final localByOrigin = <int, VerseEntity>{
      for (var v in local.where((v) => v.originId != null))
        v.originId!: v
    };

    int added = 0, updated = 0, preserved = 0, deleted = 0;
    final now = DateTime.now().millisecondsSinceEpoch;

    // Process remote verses
    for (final remoteVerse in remote.verses) {
      final localVerse = localByOrigin[remoteVerse.id];

      if (localVerse == null) {
        // NEW VERSE - add it
        final newVerse = VerseEntity(
          remoteVerse.reference,
          remoteVerse.passage,
          source: remoteVerse.source,
          topic: remoteVerse.topic,
          image: remoteVerse.image,
          commit: remoteVerse.commit,
          review: remoteVerse.review,
          level: remoteVerse.level,
          shared: remoteVerse.shared,
          accountId: tag.accountId,
          originId: remoteVerse.id,
          originRefreshed: now, // Publisher controls
          tags: {tagId: tag.text},
        );
        await _verseRepo.create(newVerse);
        added++;
      } else if (localVerse.isSubscriptionControlled) {
        // UPDATABLE - publisher still controls (originRefreshed != null)
        final updatedVerse = localVerse.copyWith(
          reference: remoteVerse.reference,
          passage: remoteVerse.passage,
          source: remoteVerse.source,
          topic: remoteVerse.topic,
          image: remoteVerse.image,
          originRefreshed: now, // Update timestamp
        );
        await _verseRepo.update(updatedVerse);
        updated++;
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
        final deletedVerse = localVerse.copyWith(
          deleted: true,
        );
        await _verseRepo.update(deletedVerse);
        deleted++;
      }
    }

    // Update tag's refresh timestamp
    final updatedTag = tag.copyWith(
      originRefreshed: now,
    );
    await _tagRepo.update(updatedTag);

    // Sync changes to backend
    await _replicationService.replicate();

    return SyncResult(
      added: added,
      updated: updated,
      preserved: preserved,
      deleted: deleted,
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
    final tag = await _tagRepo.read(tagId);
    if (tag == null) {
      throw Exception('Tag $tagId not found');
    }
    if (!tag.isFromSubscription) {
      throw Exception('Tag $tagId is not a subscription');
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
  /// Makes a single API call to check all subscriptions efficiently.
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

    final deckIds = subscriptionTags.map((t) => t.originId!).toList();
    final metadata = await _collectionService.getMetadata(deckIds);

    return {
      for (var tag in subscriptionTags)
        tag.id!: () {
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
        }()
    };
  }

  /// Unsubscribes from a collection.
  ///
  /// If keepVerses is true, removes origin FKs but keeps the verses.
  /// If keepVerses is false, soft-deletes the tag and all verses.
  ///
  /// Throws [Exception] if the tag is not a subscription.
  Future<void> unsubscribe(int tagId, {bool keepVerses = true}) async {
    final tag = await _tagRepo.read(tagId);
    if (tag == null) {
      throw Exception('Tag $tagId not found');
    }
    if (!tag.isFromSubscription) {
      throw Exception('Tag $tagId is not a subscription');
    }

    if (keepVerses) {
      // Remove origin FKs from tag and verses
      final updatedTag = tag.copyWith(
        nullValues: ['originId', 'originRefreshed'],
      );
      await _tagRepo.update(updatedTag);

      // Update verses to remove origin FKs
      final allVerses = await _verseRepo.readList(accountId: tag.accountId);
      final tagVerses = allVerses
          .where((v) => v.tags.containsKey(tagId) && v.originId != null)
          .toList();

      for (final verse in tagVerses) {
        final updatedVerse = verse.copyWith(
          nullValues: ['originId', 'originRefreshed'],
        );
        await _verseRepo.update(updatedVerse);
      }
    } else {
      // Soft delete tag and all verses
      final deletedTag = tag.copyWith(
        deleted: true,
      );
      await _tagRepo.update(deletedTag);

      final allVerses = await _verseRepo.readList(accountId: tag.accountId);
      final tagVerses =
          allVerses.where((v) => v.tags.containsKey(tagId)).toList();

      for (final verse in tagVerses) {
        final deletedVerse = verse.copyWith(
          deleted: true,
        );
        await _verseRepo.update(deletedVerse);
      }
    }

    // Sync changes to backend
    await _replicationService.replicate();
  }

  /// Gets all subscriptions for the current account.
  ///
  /// Returns a list of TagEntity where originId is not null.
  Future<List<TagEntity>> getSubscriptions() async {
    final account = _currentAccount.state;
    if (account == null) {
      return [];
    }

    final tags = await _tagRepo.readList(accountId: account.id);
    return tags.where((t) => t.isFromSubscription && !t.deleted).toList();
  }

  /// Checks if the current account is subscribed to a specific deck.
  ///
  /// Returns true if any non-deleted tag has originId matching the deckId.
  Future<bool> isSubscribed(int deckId) async {
    final subscriptions = await getSubscriptions();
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

    await _verseRepo.update(updatedVerse);
  }
}
