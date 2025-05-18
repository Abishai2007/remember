import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

/// Adapter for Locale
class LocaleAdapter<T extends Locale> extends TypeAdapter<T> {
  @override
  final int typeId = 5;

  const LocaleAdapter();

  @override
  T read(BinaryReader reader) {
    return TextUtil.toLocale(reader.readString()) as T;
  }

  @override
  void write(BinaryWriter writer, Locale obj) {
    writer.writeString(obj.toString());
  }
}