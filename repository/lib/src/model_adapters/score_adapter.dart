import 'package:hive/hive.dart';
import 'package:repository_core/repository_core.dart';
import 'package:time_machine/time_machine.dart';

import '../../repository.dart';

class ScoreAdapter extends EntityAdapter<ScoreEntity> {
  @override
  final int typeId;

  ScoreAdapter(this.typeId);

  @override
  int get numOfFields => super.numOfFields + 4;

  @override
  ScoreEntity create(Map<int, dynamic> fields) {
    return ScoreEntity(vkey: fields[3] as String,
        date: fields[4] as LocalDate?,
        change: fields[5] as int?,
        accountId: fields[6] as String?,
        id: fields[0] as String?,
        modified: fields[1] as int?,
        deleted: fields[2] as bool?);
  }

  @override
  int writeFields(BinaryWriter writer, ScoreEntity obj) {
    var index = super.writeFields(writer, obj);
    writer
      ..writeByte(index++)
      ..write(obj.vkey)
      ..writeByte(index++)
      ..write(obj.date)
      ..writeByte(index++)
      ..write(obj.change)
      ..writeByte(index++)
      ..write(obj.accountId);
    return index;
  }
}
