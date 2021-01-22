// enum VisibilityFilter { NEW, DUE, KNOWN }

class VisibilityFilter {
  final String query;
  final List<int> tags;

  VisibilityFilter({this.query, this.tags = const []});

  @override
  String toString() => 'VisibilityFilter { query: $query, tags: $tags }';

}


