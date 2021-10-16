import 'package:hive/hive.dart';
import 'package:repository_core/repository_core.dart';

import '../../repository.dart';

class VerseAdapter extends EntityAdapter<VerseEntity> {
  @override
  final int typeId;

  VerseAdapter(this.typeId);

  @override
  int get numOfFields => super.numOfFields + 10;


  @override
  VerseEntity create(Map<int, dynamic> fields) {
    return VerseEntity(fields[3], fields[4],
        source: fields[5],
        topic: fields[6],
        image: fields[7],
        commit: fields[8],
        review: fields[9],
        level: fields[10],
        tags: fields[11] != null ? Map<String, String>.from(fields[9]) : {},
        accountId: fields[12],
        id: fields[0] as String,
        modified: fields[1] as int,
        deleted: fields[2] as bool);
  }


  @override
  int writeFields(BinaryWriter writer, VerseEntity obj) {
    var index = super.writeFields(writer, obj);
    writer
      ..writeByte(index++)
      ..write(obj.reference)
      ..writeByte(index++)
      ..write(obj.passage)
      ..writeByte(index++)
      ..write(obj.source)
      ..writeByte(index++)
      ..write(obj.topic)
      ..writeByte(index++)
      ..write(obj.image)
      ..writeByte(index++)
      ..write(obj.commit)
      ..writeByte(index++)
      ..write(obj.review)
      ..writeByte(index++)
      ..write(obj.level)
      ..writeByte(index++)
      ..write(obj.tags)
      ..writeByte(index++)
      ..write(obj.accountId);
    return index;
  }
}