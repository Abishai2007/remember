import 'dart:ui';

import 'package:hive_ce_flutter/hive_flutter.dart';

/// Adapter for Color
class ColorAdapter<T extends Color> extends TypeAdapter<T> {
  @override
  final int typeId = 9;

  const ColorAdapter();

  @override
  T read(BinaryReader reader) {
    return Color(reader.readInt()) as T;
  }

  @override
  void write(BinaryWriter writer, Color obj) {
    writer.writeInt(obj.toARGB32());
  }
}