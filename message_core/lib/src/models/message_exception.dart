import 'dart:convert';

class MessageException implements Exception {
  final Map<String, List<String>> messages;

  MessageException(this.messages);

  @override
  String toString() {
    return 'MessageException { messages: ${jsonEncode(this.messages)} }';
  }
}