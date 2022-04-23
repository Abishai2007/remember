import 'dart:async';
import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:repository/repository.dart';

import '../../repository.dart';

abstract class EntitiesRepositoryHttp<T extends Entity>
    extends EntitiesRepository<T> {
  final String path;
  late final AuthService authService;
  late final HttpService httpService;

  EntitiesRepositoryHttp(this.path) {
    authService = inject.get<AuthBloc>().service;
    httpService = HttpService();
  }

  @override
  Future<T> read(int id, {int? accountId}) async {
    final response = await (authService
        .call((headers) => httpService.getItem(path, id, headers)));
    return parseItem(jsonDecode(utf8.decode(response.body.codeUnits)));
  }

  @override
  Future create(T entity) async {
    final response = await authService
        .call((headers) => httpService.postItem(path, stamp(entity), headers));
  }

  @override
  Future update(T entity) async {
    final response = await authService
        .call((headers) => httpService.patchItem(path, stamp(entity), headers));
  }

  @override
  Future delete(T entity) async {
    final response = await authService.call(
        (headers) => httpService.deleteItem(path, stamp(entity), headers));
  }

  @override
  Future<List<T>> readList(
      {int? accountId, bool? deleted = false, int? since, int? client }) async {
    final response = await (authService.call((headers) => httpService.getList(
        path,
        accountId: accountId,
        deleted: deleted,
        since: since,
        client: client,
        headers: headers)));
    return parseList(jsonDecode(utf8.decode(response.body.codeUnits)));
  }

  @override
  Future createList(List<T> entities) async {
    final response = await authService.call(
        (headers) => httpService.postList(path, stampAll(entities), headers));
  }

  @override
  Future updateList(List<T> entities, {bool isAlreadyStamped = false}) async {
    if (!isAlreadyStamped) entities = stampAll(entities);
    final response = await authService
        .call((headers) => httpService.patchList(path, entities, headers));
  }

  @override
  Future deleteList(List<T> entities) async {
    final response = await authService.call(
        (headers) => httpService.deleteList(path, stampAll(entities), headers));
  }

  List<T> sample() {
    return [];
  }

  List<T> parseList(List<dynamic> items) {
    return items
        .map((item) => parseItem(item as Map<String, dynamic>))
        .toList();
  }

  T parseItem(Map<String, dynamic>? json);
}
