// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verse_order.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class VerseOrderAdapter extends TypeAdapter<VerseOrder> {
  @override
  final typeId = 8;

  @override
  VerseOrder read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return VerseOrder.ALPHABET_ASC;
      case 1:
        return VerseOrder.CANON_ASC;
      case 2:
        return VerseOrder.TOPIC_ASC;
      case 3:
        return VerseOrder.DATE_ASC;
      case 4:
        return VerseOrder.LEVEL_ASC;
      case 5:
        return VerseOrder.RANDOM;
      case 6:
        return VerseOrder.ALPHABET_DESC;
      case 7:
        return VerseOrder.CANON_DESC;
      case 8:
        return VerseOrder.TOPIC_DESC;
      case 9:
        return VerseOrder.DATE_DESC;
      case 10:
        return VerseOrder.LEVEL_DESC;
      case 11:
        return VerseOrder.ID;
      default:
        return VerseOrder.ALPHABET_ASC;
    }
  }

  @override
  void write(BinaryWriter writer, VerseOrder obj) {
    switch (obj) {
      case VerseOrder.ALPHABET_ASC:
        writer.writeByte(0);
      case VerseOrder.CANON_ASC:
        writer.writeByte(1);
      case VerseOrder.TOPIC_ASC:
        writer.writeByte(2);
      case VerseOrder.DATE_ASC:
        writer.writeByte(3);
      case VerseOrder.LEVEL_ASC:
        writer.writeByte(4);
      case VerseOrder.RANDOM:
        writer.writeByte(5);
      case VerseOrder.ALPHABET_DESC:
        writer.writeByte(6);
      case VerseOrder.CANON_DESC:
        writer.writeByte(7);
      case VerseOrder.TOPIC_DESC:
        writer.writeByte(8);
      case VerseOrder.DATE_DESC:
        writer.writeByte(9);
      case VerseOrder.LEVEL_DESC:
        writer.writeByte(10);
      case VerseOrder.ID:
        writer.writeByte(11);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VerseOrderAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
