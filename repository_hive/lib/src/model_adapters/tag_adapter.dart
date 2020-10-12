import 'package:hive/hive.dart';
import 'package:repository_core/repository_core.dart';

class TagAdapter extends TypeAdapter<Tag> {
  @override
  final typeId = 1;

  @override
  Tag read(BinaryReader reader) {
    var numOfFields = reader.readByte();
    var fields = <int, dynamic>{
      for (var i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Tag(
      fields[0] as String,
      id: fields[1]
    );
  }

  @override
  void write(BinaryWriter writer, Tag obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.text)
      ..writeByte(1)
      ..write(obj.id)
    ;
  }
}