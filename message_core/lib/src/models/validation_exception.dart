import 'dart:convert';

class RemoteException implements Exception {
  final Map<String, List<String>> messages;

  RemoteException(this.messages);

  @override
  String toString() {
    return 'ValidationException { messages: ${jsonEncode(this.messages)} }';
  }
}