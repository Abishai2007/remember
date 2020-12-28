import 'entity.dart';

class AccountEntity extends Entity {
  final String name;
  final String language;
  final String langRef;
  final int reviewLimit;
  final int dailyGoal;
  final double reviewFrequency;

  AccountEntity(this.name,
      {this.language = 'en',
      this.langRef = 'en',
      this.reviewLimit = 100,
      this.dailyGoal,
      this.reviewFrequency = 2.0,
      int id,
      int modified,
      bool deleted})
      : super(id: id, modified: modified, deleted: deleted);

  AccountEntity copyWith({
    String name,
    String language,
    String langRef,
    int reviewLimit,
    int dailyGoal,
    double reviewFrequency,
    int id,
    int modified,
    bool deleted,
    List<String> nullValues = const [],
  }) {
    return AccountEntity(name ?? this.name,
        language: language ?? this.language,
        langRef:
            langRef ?? (nullValues.contains('langRef') ? null : this.langRef),
        reviewLimit: reviewLimit ??
            (nullValues.contains('reviewLimit') ? null : this.reviewLimit),
        dailyGoal: dailyGoal ??
            (nullValues.contains('dailyGoal') ? null : this.dailyGoal),
        reviewFrequency: reviewFrequency ?? this.reviewFrequency,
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
        reviewLimit,
        dailyGoal,
        reviewFrequency,
      ];

  @override
  String toString() {
    return 'Account {  name: $name,  language: $language,  langRef: $langRef, '
        'reviewLimit: $reviewLimit,  dailyGoal: $dailyGoal, '
        'reviewFrequency: $reviewFrequency, id: $id, modified: $modified, deleted: $deleted }';
  }

  Map<String, Object> toJson() {
    final map = super.toJson();
    map.addAll({
      'name': name,
      'language': language,
      'lang_ref': langRef,
      'review_limit': reviewLimit,
      'daily_goal': dailyGoal,
      'review_frequency': reviewFrequency,
    });
    return map;
  }

  static AccountEntity fromJson(Map<String, Object> json) {
    return AccountEntity(
      json['name'] as String,
      language: json['language'] as String,
      langRef: json['lang_ref'] as String,
      reviewLimit: json['review_limit'] as int,
      dailyGoal: json['daily_goal'] as int,
      reviewFrequency: json['review_frequency'] as double,
      id: json['id'] as int,
      modified: json['modified'] as int,
      deleted: json['deleted'] as bool,
    );
  }
}
