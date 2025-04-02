import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../repository.dart';

class Accountable extends Entity {
  @HiveField(12)
  final int? accountId;

  Accountable({
    this.accountId,
    super.id,
    super.modified,
    super.modifiedBy,
    super.deleted,
  });

  @override
  Accountable copyWith({
    int? accountId,
    int? id,
    int? modified,
    int? modifiedBy,
    bool? deleted,
  }) {
    return Accountable(
      accountId: accountId ?? this.accountId,
      id: id ?? this.id,
      modified: modified ?? this.modified,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      deleted: deleted ?? this.deleted,
    );
  }

  @override
  List<Object?> get props => [id, modified, modifiedBy, deleted, accountId];

  @override
  String toString() {
    return 'Entity { accountId: $accountId, id: $id, modified: $modified, '
        'modifiedBy: $modifiedBy, deleted: $deleted }';
  }

  @override
  Map<String, Object?> toJson() {
    final map = super.toJson();
    map.addAll({
      'account': accountId,
    });
    return map;
  }

  static Accountable fromJson(Map<String, dynamic> json) {
    return Accountable(
      accountId: json['account'] as int,
      id: json['id'] as int?,
      modified: json['modified'] as int?,
      modifiedBy: Entity.modifiedByFromJson(json['modified_by']),
      deleted: json['deleted'] as bool?,
    );
  }

  @override
  String get label {
    return id.toString();
  }
}
