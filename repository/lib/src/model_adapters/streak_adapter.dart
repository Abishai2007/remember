import 'package:hive_ce_flutter/hive_flutter.dart';

import '../models/streak.dart';

/// Adapter for Streak
class StreakAdapter extends TypeAdapter<Streak> {
  @override
  final int typeId = 10;

  const StreakAdapter();

  @override
  Streak read(BinaryReader reader) {
    return Streak.parse(reader.readString());
  }

  @override
  void write(BinaryWriter writer, Streak obj) {
    writer.writeString(obj.toString());
  }
}