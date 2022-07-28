import 'package:hive/hive.dart';
import 'package:time_machine/time_machine.dart';

import '../../repository.dart';

class ScoreAdapter extends EntityAdapter<ScoreEntity> {
  @override
  final int typeId;

  ScoreAdapter(this.typeId);

  @override
  ScoreEntity create(List fields) {
    return ScoreEntity(vkey: fields[3] as String,
        date: fields[4] as LocalDate,
        change: fields[5] as int,
        accountId: fields[6] as int,
        id: fields[0] as int,
        modified: fields[1] as int,
        deleted: fields[2] as bool);
  }

  @override
  int writeFields(BinaryWriter writer, ScoreEntity obj) {
    var index = super.writeFields(writer, obj);
    for(var value in [obj.vkey, obj.date, obj.change, obj.accountId]) {
      writeField(writer, index++, value);
    }
    return index;
  }
}
