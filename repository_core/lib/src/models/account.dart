import 'entity.dart';

class AccountEntity extends Entity {
  final String name;
  final String language;
  final String langRef;
  final double reviewFrequency;
  final int reviewLimit;
  final int dailyGoal;
  final String canon; // todo: add to database

  AccountEntity(this.name,
      {this.language = 'en',
      this.langRef = 'en',
      this.reviewFrequency = 2.0,
      this.reviewLimit = 100,
      this.dailyGoal,
      this.canon = 'lut',
      int id,
      int modified,
      bool deleted})
      : super(id: id, modified: modified, deleted: deleted);

  AccountEntity copyWith({
    String name,
    String language,
    String langRef,
    double reviewFrequency,
    int reviewLimit,
    int dailyGoal,
    int id,
    int modified,
    bool deleted,
    List<String> nullValues = const [],
  }) {
    return AccountEntity(name ?? this.name,
        language: language ?? this.language,
        langRef:
            langRef ?? (nullValues.contains('langRef') ? null : this.langRef),
        reviewFrequency: reviewFrequency ?? this.reviewFrequency,
        reviewLimit: reviewLimit ??
            (nullValues.contains('reviewLimit') ? null : this.reviewLimit),
        dailyGoal: dailyGoal ??
            (nullValues.contains('dailyGoal') ? null : this.dailyGoal),
        id: id ?? this.id,
        modified: modified ?? this.modified,
        deleted: deleted ?? this.deleted);
  }

  @override
  List<Object> get props =>
      super.props +
      [
        name,
        language,
        langRef,
        reviewFrequency,
        reviewLimit,
        dailyGoal,
        canon,
      ];

  @override
  String toString() {
    return 'Account {  name: $name,  language: $language,  langRef: $langRef, '
        'reviewFrequency: $reviewFrequency, reviewLimit: $reviewLimit,  '
        'dailyGoal: $dailyGoal, '
        'id: $id, modified: $modified, deleted: $deleted }';
  }

  Map<String, Object> toJson() {
    final map = super.toJson();
    map.addAll({
      'name': name,
      'language': language,
      'lang_ref': langRef,
      'review_frequency': reviewFrequency,
      'review_limit': reviewLimit,
      'daily_goal': dailyGoal,
    });
    return map;
  }

  static AccountEntity fromJson(Map<String, Object> json) {
    return AccountEntity(
      json['name'] as String,
      language: json['language'] as String,
      langRef: json['lang_ref'] as String,
      reviewFrequency: json['review_frequency'] as double,
      reviewLimit: json['review_limit'] as int,
      dailyGoal: json['daily_goal'] as int,
      id: json['id'] as int,
      modified: json['modified'] as int,
      deleted: json['deleted'] as bool,
    );
  }

  @override
  String get label {
    return name;
  }
}
