class SubscriptionResult {
  final int tagId;
  final int versesAdded;
  final String message;

  SubscriptionResult({
    required this.tagId,
    required this.versesAdded,
    this.message = '',
  });

  @override
  String toString() {
    return 'SubscriptionResult { tagId: $tagId, versesAdded: $versesAdded, message: $message }';
  }
}

class SyncResult {
  final int added;
  final int updated;
  final int preserved;
  final int deleted;

  SyncResult({
    required this.added,
    required this.updated,
    required this.preserved,
    this.deleted = 0,
  });

  String get summary =>
      'Added: $added, Updated: $updated, Preserved: $preserved${deleted > 0 ? ', Deleted: $deleted' : ''}';

  @override
  String toString() {
    return 'SyncResult { added: $added, updated: $updated, preserved: $preserved, deleted: $deleted }';
  }
}
