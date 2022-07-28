import 'package:hive/hive.dart';

import '../../repository.dart';

abstract class EntityAdapter<E extends Entity> extends TypeAdapter<E> {

  @override
  E read(BinaryReader reader) {
    var fields = [
      for (; next(reader);) reader.read(),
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
    for(var value in [obj.id, obj.modified, obj.deleted]) {
      writeField(writer, index++, value);
    }
    return index;
  }

  void writeField(BinaryWriter writer, int i, value) {
    writer
      ..writeByte(i)
      ..write(value);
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
    return enumFrom<T>(values, fields[i]);
  }
}
