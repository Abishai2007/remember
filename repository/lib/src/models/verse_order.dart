import 'package:hive_ce_flutter/hive_flutter.dart';

part 'verse_order.g.dart';

@HiveType(typeId: 8)
enum VerseOrder {
  @HiveField(0)
  ALPHABET_ASC,
  @HiveField(1)
  CANON_ASC,
  @HiveField(2)
  TOPIC_ASC,
  @HiveField(3)
  DATE_ASC,
  @HiveField(4)
  LEVEL_ASC,
  @HiveField(5)
  RANDOM,
  @HiveField(6)
  ALPHABET_DESC,
  @HiveField(7)
  CANON_DESC,
  @HiveField(8)
  TOPIC_DESC,
  @HiveField(9)
  DATE_DESC,
  @HiveField(10)
  LEVEL_DESC,
  @HiveField(11) // internal: not user-selectable, not synced to server
  ID,
}

extension VerseOrderX on VerseOrder {
  static final _baseSuffix = RegExp(r'_(ASC|DESC)$');

  /// The base option name (e.g. 'ALPHABET', 'DATE')
  String get base => name.replaceAll(_baseSuffix, '');

  /// The sensible default direction for each base option
  static VerseOrder defaultFor(String base) => switch (base) {
        'RANDOM' => VerseOrder.RANDOM,
        _ => VerseOrder.values.firstWhere(
              (v) => v.name == '${base}_ASC',
              orElse: () => VerseOrder.CANON_ASC,
            ),
      };

  /// The opposite direction
  VerseOrder get toggled => switch (this) {
        VerseOrder.ALPHABET_ASC => VerseOrder.ALPHABET_DESC,
        VerseOrder.ALPHABET_DESC => VerseOrder.ALPHABET_ASC,
        VerseOrder.CANON_ASC => VerseOrder.CANON_DESC,
        VerseOrder.CANON_DESC => VerseOrder.CANON_ASC,
        VerseOrder.TOPIC_ASC => VerseOrder.TOPIC_DESC,
        VerseOrder.TOPIC_DESC => VerseOrder.TOPIC_ASC,
        VerseOrder.DATE_ASC => VerseOrder.DATE_DESC,
        VerseOrder.DATE_DESC => VerseOrder.DATE_ASC,
        VerseOrder.LEVEL_ASC => VerseOrder.LEVEL_DESC,
        VerseOrder.LEVEL_DESC => VerseOrder.LEVEL_ASC,
        VerseOrder.RANDOM => VerseOrder.RANDOM,
        VerseOrder.ID => VerseOrder.ID,
      };

  bool get isAscending => name.endsWith('_ASC');
}
