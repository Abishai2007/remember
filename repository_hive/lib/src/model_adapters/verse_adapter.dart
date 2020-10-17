import 'package:hive/hive.dart';
import 'package:repository_core/repository_core.dart';
import 'package:time_machine/time_machine.dart';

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
      fields[0],
      fields[1],
      source: fields[2],
      topic: fields[3],
      commit: fields[4],
      review: fields[5],
      id: fields[6]
    );
  }

  @override
  void write(BinaryWriter writer, Verse obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.reference)
      ..writeByte(1)
      ..write(obj.passage)
      ..writeByte(2)
      ..write(obj.source)
      ..writeByte(3)
      ..write(obj.topic)
      ..writeByte(4)
      ..write(obj.commit)
      ..writeByte(5)
      ..write(obj.review)
      ..writeByte(6)
      ..write(obj.id)
    ;
  }
}