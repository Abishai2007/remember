import 'package:hive/hive.dart';

import '../../repository.dart';

abstract class EntityAdapter<E extends Entity> extends TypeAdapter<E> {
  int get numOfFields => 3;

  @override
  E read(BinaryReader reader) {
    var fields = [
      for (var i = 0; i < numOfFields; i++) next(reader) ? reader.read() : null,
    ];
    return create(fields);
  }

  bool next(BinaryReader reader) {
    try {
      reader.readByte();
    } on RangeError {
      return false;
    }
    return true;
  }

  E create(List fields);

  @override
  void write(BinaryWriter writer, E obj) {
    writeFields(writer, obj);
  }

  int writeFields(BinaryWriter writer, E obj) {
    var index = 0;
    writer
      ..writeByte(index++)
      ..write(obj.id)
      ..writeByte(index++)
      ..write(obj.modified) // todo: modifiedBy?
      ..writeByte(index++)
      ..write(obj.deleted);
    return index;
  }

  T readField<T>(List fields, int i, T defaultValue) {
    try {
      return fields[i];
    } catch (e) {
      print('Error while reading field $i: $e');
      return defaultValue;
    }
  }

  T readEnum<T extends Enum>(List<T> values, List fields, int i) {
    int intValue = readField<int>(fields, i, 0);
    return fromInt<T>(values, intValue);
  }
}
