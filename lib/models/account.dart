import 'package:remem_me/models/book.dart';
import 'package:repository/repository.dart';

class Account extends AccountEntity {
  final Map<String, Book>? books;

  Account(
    String name, {
    String language = 'en',
    String? langRef,
    double reviewFrequency = 2.0,
    int reviewLimit = 100,
    int dailyGoal = 0,
    bool referenceIncluded = false,
    bool topicPreferred = false,
    String? defaultSource,
    String canon = 'lut',
    VerseOrder orderNew = VerseOrder.CANON,
    VerseOrder orderDue = VerseOrder.LEVEL,
    VerseOrder orderKnown = VerseOrder.DATE,
    VerseOrder orderAll = VerseOrder.CANON,
    List<int> importedDecks = const [],
    int? id,
    int? modified,
    int? modifiedBy,
    bool? deleted,
    this.books, // transient
  }) : super(name,
            language: language,
            langRef: langRef,
            reviewFrequency: reviewFrequency,
            reviewLimit: reviewLimit,
            dailyGoal: dailyGoal,
            referenceIncluded: referenceIncluded,
            topicPreferred: topicPreferred,
            defaultSource: defaultSource,
            canon: canon,
            orderNew: orderNew,
            orderDue: orderDue,
            orderKnown: orderKnown,
            orderAll: orderAll,
            importedDecks: importedDecks,
            id: id,
            modified: modified,
            modifiedBy: modifiedBy,
            deleted: deleted);

  Account copyWith({
    String? name,
    String? language,
    String? langRef,
    double? reviewFrequency,
    int? reviewLimit,
    int? dailyGoal,
    bool? referenceIncluded,
    bool? topicPreferred,
    String? defaultSource,
    String? canon,
    VerseOrder? orderNew,
    VerseOrder? orderDue,
    VerseOrder? orderKnown,
    VerseOrder? orderAll,
    List<int>? importedDecks,
    int? id,
    int? modified,
    int? modifiedBy,
    bool? deleted,
    Map<String, Book>? books,
    List<String> nullValues = const [],
  }) {
    return Account(
      name ?? this.name,
      language: language ?? this.language,
      langRef:
          langRef ?? (nullValues.contains('langRef') ? null : this.langRef),
      reviewFrequency: reviewFrequency ?? this.reviewFrequency,
      reviewLimit: reviewLimit ?? this.reviewLimit,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      referenceIncluded: referenceIncluded ?? this.referenceIncluded,
      topicPreferred: topicPreferred ?? this.topicPreferred,
      defaultSource: defaultSource ??
          (nullValues.contains('defaultSource') ? null : this.defaultSource),
      canon: canon ?? this.canon,
      orderNew: orderNew ?? this.orderNew,
      orderDue: orderDue ?? this.orderDue,
      orderKnown: orderKnown ?? this.orderKnown,
      orderAll: orderAll ?? this.orderAll,
      importedDecks: importedDecks ?? this.importedDecks,
      id: id ?? this.id,
      modified: modified ?? this.modified,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      deleted: deleted ?? this.deleted,
      books: books ?? this.books,
    );
  }

  Account.fromEntity(AccountEntity entity, {this.books = const {}})
      : super(entity.name,
            language: entity.language,
            langRef: entity.langRef,
            reviewFrequency: entity.reviewFrequency,
            reviewLimit: entity.reviewLimit,
            dailyGoal: entity.dailyGoal,
            referenceIncluded: entity.referenceIncluded,
            topicPreferred: entity.topicPreferred,
            defaultSource: entity.defaultSource,
            canon: entity.canon,
            orderNew: entity.orderNew,
            orderDue: entity.orderDue,
            orderKnown: entity.orderKnown,
            orderAll: entity.orderAll,
            importedDecks: entity.importedDecks,
            id: entity.id,
            modified: entity.modified,
            modifiedBy: entity.modifiedBy,
            deleted: entity.deleted);

  String referenceLanguage() {
    return langRef ?? language;
  }
}
