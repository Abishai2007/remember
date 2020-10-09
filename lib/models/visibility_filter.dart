// enum VisibilityFilter { NEW, DUE, KNOWN }

class VisibilityFilter {
  final String query;
  final List<int> tags;

  VisibilityFilter({this.query, this.tags});

  @override
  String toString() => 'VisibilityFilter { query: $query, tags: $tags }';

}


