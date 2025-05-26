import 'package:app_core/app_core.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';


/// Adapter for LocalDate
class LocalDateAdapter<T extends LocalDate> extends TypeAdapter<T> {
  @override
  final int typeId = 0;

  const LocalDateAdapter();

  @override
  T read(BinaryReader reader) {
    return LocalDate.epoch(reader.readInt()) as T;
  }

  @override
  void write(BinaryWriter writer, LocalDate obj) {
    writer.writeInt(obj.epochDay);
  }
}