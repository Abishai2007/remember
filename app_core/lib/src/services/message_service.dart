import 'package:app_core/app_core.dart';
import 'package:app_core/src/widgets/widgets.dart';
import 'package:flutter/material.dart';

class MessageService {
  static final MessageService _instance = MessageService._internal();

  factory MessageService() {
    return _instance;
  }

  MessageService._internal();

  void show(SnackBar snackBar) {
    scaffoldMessengerKey.currentState!.showSnackBar(snackBar);
  }

  void info(String message) {
    scaffoldMessengerKey.currentState!.showSnackBar(SnackBar(
      content: Text(message),
    ));
  }

  void warn(String message) {
    scaffoldMessengerKey.currentState!.clearSnackBars();
    scaffoldMessengerKey.currentState!.showSnackBar(SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 5),
    ));
  }

  void flash(String message, {bool isCloseable = false, String? font}) {
    scaffoldMessengerKey.currentState!.showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      padding: EdgeInsets.zero,
      content: FlashText(message, isCloseable: isCloseable, font: font),
      duration: const Duration(seconds: 300),
    ));
  }

  void clear() {
    scaffoldMessengerKey.currentState!.removeCurrentSnackBar();
  }
}
