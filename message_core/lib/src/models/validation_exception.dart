import 'dart:convert';

class RepositoryException implements Exception {
  final Map<String, List<String>> messages;

  RepositoryException(this.messages);

  @override
  String toString() {
    return 'RepositoryException { messages: ${jsonEncode(this.messages)} }';
  }
}