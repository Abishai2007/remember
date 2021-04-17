import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:message_core/message_core.dart';
import 'package:repository_hive/repository_hive.dart';

import '../../repository_http.dart';
import '../const.dart';


class LegacyService {
  static LegacyService _instance;
  final LegacyBloc legacyBloc;

  factory LegacyService(LegacyBloc legacyBloc) {
    if (_instance == null) {
      _instance = LegacyService._internal(legacyBloc);
    }
    return _instance;
  }

  LegacyService._internal(this.legacyBloc);
  

  Future<AuthState> attachAccount({
    @required String name,
    @required String password,
  }) async {
    final email = await Settings().load(Settings.USER_EMAIL);
    final credentials =
    jsonEncode({'email': email, 'name': name, 'password': password});
    try {
      final response = await http.post(
          Uri.http(LEGACY_SERVER, '/attach/'),
          body: credentials,
          headers: _headers());
      if ([200].contains(response.statusCode)) {
        return AttachSuccess(_parseMessages(jsonDecode(response.body)),
            {'email': email, 'password': password});
      } else {
        var messages = {
          'messages': ['The server responded with an error.']
        }; // todo: t8
        if (response.statusCode < 500)
          messages = _parseMessages(jsonDecode(response.body));
        return AttachFailure(
            messages, {'email': email, 'password': password});
      }
    } on Exception catch (e) {
      var messages = {
        'messages': [L10n.current.t8('Connection.error') + ' (${e.runtimeType}: $e)']
      };
      MessageService().warn(messages['messages'].first);
      return AttachFailure(
          messages, {'email': email, 'password': password});
    }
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
