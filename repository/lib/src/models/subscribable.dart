import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../repository.dart';

/// Abstract base class for entities that can be subscribed to (Tag, Verse)
///
/// Provides subscription tracking via origin ForeignKey and smart sync control.
/// Fields 41-42 are in the "shared capabilities" zone (40+) for semantic grouping
/// across multiple entity types.
abstract class Subscribable extends Accountable {
  /// Source entity ID if this is a subscription copy (ForeignKey)
  @HiveField(41)
  final int? originId;

  /// Timestamp (ms) of last sync. Dual purpose:
  /// - Non-null: Publisher controls this entity (auto-update on sync)
  /// - Null: User customized, preserve changes during sync
  @HiveField(42)
  final int? originRefreshed;

  Subscribable({
    this.originId,
    this.originRefreshed,
    super.accountId,
    super.id,
    super.modified,
    super.modifiedBy,
    super.deleted,
  });

  /// Check if this entity is a subscription copy
  bool get isFromSubscription => originId != null;

  /// Check if this entity is still controlled by publisher (not customized)
  /// When false (originRefreshed == null), user has customized and sync should preserve changes
  bool get isSubscriptionControlled => originRefreshed != null;

  @override
  List<Object?> get props => super.props + [originId, originRefreshed];

  @override
  String toString() {
    return 'Subscribable { originId: $originId, originRefreshed: $originRefreshed, '
        'accountId: $accountId, id: $id, modified: $modified, '
        'modifiedBy: $modifiedBy, deleted: $deleted }';
  }

  @override
  Map<String, Object?> toJson() {
    final map = super.toJson();
    map.addAll({
      'origin': originId,
      'origin_refreshed': originRefreshed,
    });
    return map;
  }

  @override
  String get label {
    return id.toString();
  }
}
