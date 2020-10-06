import 'package:hive/hive.dart';
import 'package:verses_repository_core/verses_repository_core.dart';

class VerseAdapter extends TypeAdapter<Verse> {
  @override
  final typeId = 0;

  @override
  Verse read(BinaryReader reader) {
    var numOfFields = reader.readByte();
    var fields = <int, dynamic>{
      for (var i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Verse(
      fields[0] as String,
      fields[1] as String,
      due: fields[2],
      id: fields[3]
    );
  }

  @override
  void write(BinaryWriter writer, Verse obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.reference)
      ..writeByte(1)
      ..write(obj.passage)
      ..writeByte(2)
      ..write(obj.due)
      ..writeByte(3)
      ..write(obj.id)
    ;
  }
}