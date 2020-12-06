import 'package:hive/hive.dart';
import 'package:time_machine/time_machine.dart';

/// Adapter for DateTime
class LocalDateAdapter<T extends LocalDate> extends TypeAdapter<T> {
  @override
  final typeId;

  LocalDateAdapter(this.typeId);

  @override
  T read(BinaryReader reader) {
    return LocalDate.fromEpochDay(reader.readInt());
  }

  @override
  void write(BinaryWriter writer, LocalDate obj) {
    writer.writeInt(obj.epochDay);
  }
}