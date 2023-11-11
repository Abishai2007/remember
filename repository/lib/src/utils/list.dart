import 'dart:ui';

import 'package:collection/collection.dart';

import '../../repository.dart';

abstract class ListUtil {
  static List<T> update<T extends Entity>(
      ({List<T> original, List<T> updated}) items) {
    return items.original
        .map((original) =>
            items.updated
                .firstWhereOrNull((updated) => updated.id == original.id) ??
            original)
        .where((item) => !item.deleted)
        .toList();
  }

  static List<T> toSorted<T extends Entity>(Iterable<T> items) {
    return items.toSet().toList();
  }
}
