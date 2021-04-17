import 'dart:convert';

class ValidationException implements Exception {
  final Map<String, List<String>> messages;

  ValidationException(this.messages);

  @override
  String toString() {
    return 'ValidationException { messages: ${jsonEncode(this.messages)} }';
  }
}