// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verse.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class VerseEntityAdapter extends TypeAdapter<VerseEntity> {
  @override
  final int typeId = 1;

  @override
  VerseEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return VerseEntity(
      fields[10] as String,
      fields[11] as String,
      source: fields[12] as String?,
      topic: fields[13] as String?,
      image: fields[14] as String?,
      commit: fields[15] as LocalDate?,
      review: fields[16] as LocalDate?,
      level: fields[17] == null ? -1 : fields[17] as int,
      tags: fields[18] == null ? {} : (fields[18] as Map).cast<int, String?>(),
      accountId: fields[6] as int?,
      id: fields[0] as int?,
      modified: fields[1] as int?,
      modifiedBy: fields[2] as int?,
      deleted: fields[3] as bool?,
    );
  }

  @override
  void write(BinaryWriter writer, VerseEntity obj) {
    writer
      ..writeByte(14)
      ..writeByte(10)
      ..write(obj.reference)
      ..writeByte(11)
      ..write(obj.passage)
      ..writeByte(12)
      ..write(obj.source)
      ..writeByte(13)
      ..write(obj.topic)
      ..writeByte(14)
      ..write(obj.image)
      ..writeByte(15)
      ..write(obj.commit)
      ..writeByte(16)
      ..write(obj.review)
      ..writeByte(17)
      ..write(obj.level)
      ..writeByte(18)
      ..write(obj.tags)
      ..writeByte(6)
      ..write(obj.accountId)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.modified)
      ..writeByte(2)
      ..write(obj.modifiedBy)
      ..writeByte(3)
      ..write(obj.deleted);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VerseEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
