import 'package:equatable/equatable.dart';

class Query extends Equatable {
  final String search;
  final String language;
  final String order;

  const Query({
    this.search,
    this.language,
    this.order,
  });

  @override
  List<Object> get props => [search, language, order];

  @override
  String toString() =>
      'Query { search: $search, language: $language, order: $order }';

  Query copyWith({
    String search,
    String language,
    String order,
  }) {
    return Query(
      search: search ?? this.search,
      language: language ?? this.language,
      order: order ?? this.order,
    );
  }
}