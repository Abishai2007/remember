// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AccountEntityAdapter extends TypeAdapter<AccountEntity> {
  @override
  final int typeId = 3;

  @override
  AccountEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AccountEntity(
      fields[10] as String,
      language: fields[11] == null ? 'en' : fields[11] as String,
      langRef: fields[12] == null ? 'en' : fields[12] as String,
      reviewFrequency: fields[13] == null ? 2.0 : fields[13] as double,
      reviewLimit: fields[14] == null ? 100 : fields[14] as int,
      dailyGoal: fields[15] == null ? 0 : fields[15] as int,
      referenceIncluded: fields[16] == null ? false : fields[16] as bool,
      topicPreferred: fields[17] == null ? false : fields[17] as bool,
      defaultSource: fields[18] as String?,
      canon: fields[19] == null ? Canon.lut : fields[19] as Canon,
      fontType: fields[20] as FontType,
      orderNew:
          fields[21] == null ? VerseOrder.CANON : fields[21] as VerseOrder,
      orderDue: fields[22] as VerseOrder,
      orderKnown: fields[23] as VerseOrder,
      orderAll: fields[24] as VerseOrder,
      importedDecks: (fields[25] as List).cast<int>(),
      id: fields[0] as int?,
      modified: fields[1] as int?,
      modifiedBy: fields[2] as int?,
      deleted: fields[3] as bool?,
    );
  }

  @override
  void write(BinaryWriter writer, AccountEntity obj) {
    writer
      ..writeByte(20)
      ..writeByte(10)
      ..write(obj.name)
      ..writeByte(11)
      ..write(obj.language)
      ..writeByte(12)
      ..write(obj.langRef)
      ..writeByte(13)
      ..write(obj.reviewFrequency)
      ..writeByte(14)
      ..write(obj.reviewLimit)
      ..writeByte(15)
      ..write(obj.dailyGoal)
      ..writeByte(16)
      ..write(obj.referenceIncluded)
      ..writeByte(17)
      ..write(obj.topicPreferred)
      ..writeByte(18)
      ..write(obj.defaultSource)
      ..writeByte(19)
      ..write(obj.canon)
      ..writeByte(20)
      ..write(obj.fontType)
      ..writeByte(21)
      ..write(obj.orderNew)
      ..writeByte(22)
      ..write(obj.orderDue)
      ..writeByte(23)
      ..write(obj.orderKnown)
      ..writeByte(24)
      ..write(obj.orderAll)
      ..writeByte(25)
      ..write(obj.importedDecks)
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
      other is AccountEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
