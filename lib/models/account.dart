import 'package:remem_me/models/book.dart';
import 'package:repository_core/repository_core.dart';

class Account extends AccountEntity {
  final Map<String, Book> books;

  Account(
    name, {
    language,
    langRef,
    reviewFrequency,
    reviewLimit,
    dailyGoal,
    canon,
    int id,
    int modified,
    bool deleted,
    this.books, // transient
  }) : super(name,
            language: language,
            langRef: langRef,
            reviewFrequency: reviewFrequency,
            reviewLimit: reviewLimit,
            dailyGoal: dailyGoal,
            canon: canon,
            id: id,
            modified: modified,
            deleted: deleted);

  Account.fromEntity(AccountEntity entity, {this.books = const {}})
      : super(entity.name,
            language: entity.language,
            langRef: entity.langRef,
            reviewFrequency: entity.reviewFrequency,
            reviewLimit: entity.reviewLimit,
            dailyGoal: entity.dailyGoal,
            canon: entity.canon,
            id: entity.id,
            modified: entity.modified,
            deleted: entity.deleted);

  Account copyWith({
    String name,
    String language,
    String langRef,
    double reviewFrequency,
    int reviewLimit,
    int dailyGoal,
    String canon,
    int id,
    int modified,
    bool deleted,
    Map<String, Book> books,
    List<String> nullValues = const [],
  }) {
    return Account(name ?? this.name,
        language: language ?? this.language,
        langRef:
            langRef ?? (nullValues.contains('langRef') ? null : this.langRef),
        reviewFrequency: reviewFrequency ?? this.reviewFrequency,
        reviewLimit: reviewLimit ??
            (nullValues.contains('reviewLimit') ? null : this.reviewLimit),
        dailyGoal: dailyGoal ??
            (nullValues.contains('dailyGoal') ? null : this.dailyGoal),
        canon: canon ?? this.canon,
        id: id ?? this.id,
        modified: modified ?? this.modified,
        deleted: deleted ?? this.deleted,
        books: books ?? this.books,
    );
  }

  String referenceLanguage() {
    return langRef ?? language;
  }
}
