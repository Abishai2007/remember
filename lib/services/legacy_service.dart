import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:message_core/message_core.dart';
import 'package:repository_core/repository_core.dart';
import 'package:repository_hive/repository_hive.dart';
import 'package:repository_http/repository_http.dart';


class LegacyService {
  static LegacyService _instance;

  factory LegacyService() {
    if (_instance == null) {
      _instance = LegacyService._internal();
    }
    return _instance;
  }

  LegacyService._internal();

  Future<AccountEntity> attachAccount({
    @required String name,
    @required String password,
  }) async {
    final email = await Settings().load(Settings.USER_EMAIL);
    final credentials =
        jsonEncode({'email': email, 'name': name, 'password': password});
    try {
      final response = await http.post(Uri.https(LEGACY_SERVER, '/attach/'),
          body: credentials, headers: _headers());
      if ([200].contains(response.statusCode)) {
        return AccountEntity.fromJson(jsonDecode(response.body));
      } else {
        var messages = {
          'messages': ['The server responded with an error.']
        }; // todo: t8
        if (response.statusCode < 500)
          messages = _parseMessages(jsonDecode(response.body));
        throw RepositoryException(messages);
      }
    } on SocketException catch (e) {
      MessageService().warn(
          L10n.current.t8('Connection.error') + ' (${e.runtimeType}: $e)');
    }
    return null;
  }

  Map<String, String> _headers() {
    final headers = <String, String>{
      HttpHeaders.acceptLanguageHeader: L10n.current.locale.toLanguageTag(),
      HttpHeaders.contentTypeHeader: 'application/json; charset=utf-8'
    };
    return headers;
  }

  Map<String, List<String>> _parseMessages(Map<String, dynamic> json) {
    final result = <String, List<String>>{};
    json.keys.forEach((key) {
      Iterable list = json[key];
      result[key] = list.map((msg) => msg.toString()).toList();
    });
    return result;
  }
}
