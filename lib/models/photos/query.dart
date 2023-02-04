import 'package:equatable/equatable.dart';

class Query extends Equatable {
  final String? search;
  final String? language;
  final int total;
  final int totalPages;

  const Query(
      {this.search, this.language, this.total = 0, this.totalPages = 0});

  @override
  List<Object?> get props => [search, language, total, totalPages];

  @override
  String toString() =>
      'Query { search: $search, language: $language, total: $total, totalPages: $totalPages }';

  Query copyWith(
      {String? search, String? language, int? total, int? totalPages}) {
    return Query(
      search: search ?? this.search,
      language: language ?? this.language,
      total: total ?? this.total,
      totalPages: totalPages ?? this.totalPages,
    );
  }
}
