import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../collections.dart';
import '../const.dart';



class CollectionsRepository {
  final String path = 'collections/';

  const CollectionsRepository();

  Future<List<Collection>> load({Map<String, String> query}) async {
    final response = await _getList(query, {});
    return parseList(jsonDecode(utf8.decode(response.body.codeUnits)));
  }

  Future<http.Response> _getList(
      Map<String, String> query, Map<String, String> headers) async {
    final uri = Uri.https(
        COLLECTIONS_SERVER, '/api/$path', query);
    final response = await http.get(uri, headers: headers);
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    return response;
  }


  @override
  Future<Collection> read(int id) async {
    final response = await _getItem(id, {});
    return parseItem(jsonDecode(utf8.decode(response.body.codeUnits)));
  }


  Future<http.Response> _getItem(int id, Map<String, String> headers) async {
    final response = await http
        .get(Uri.https(COLLECTIONS_SERVER, '/api/$path$id/'), headers: headers);
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    return response;
  }


  List<Collection> sample() {
    return [];
  }


  List<Collection> parseList(List<dynamic> items) {
    return items.map((item) => parseItem(item as Map<String, Object>)).toList();
  }


  Collection parseItem(Map<String, Object> json) {
    return Collection.fromJson(json);
  }}
