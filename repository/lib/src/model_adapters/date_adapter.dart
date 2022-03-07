import 'package:hive/hive.dart';

/// Adapter for DateTime
class DateAdapter extends TypeAdapter<DateTime> {
  static const MS_PER_DAY = 24*60*50*1000;
  @override
  final int typeId;

  DateAdapter(this.typeId);

  @override
  DateTime read(BinaryReader reader) {
    return DateTime.fromMillisecondsSinceEpoch(reader.readInt() * MS_PER_DAY);
  }

  @override
  void write(BinaryWriter writer, DateTime obj) {
    writer.writeInt((obj.millisecondsSinceEpoch / MS_PER_DAY).floor());
  }
}