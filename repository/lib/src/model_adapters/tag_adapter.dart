import 'package:hive/hive.dart';
import 'package:repository_core/repository_core.dart';

import '../../repository.dart';

class TagAdapter extends EntityAdapter<TagEntity> {
  @override
  final int typeId;

  TagAdapter(this.typeId);

  @override
  int get numOfFields => super.numOfFields + 4;

  @override
  TagEntity create(Map<int, dynamic> fields) {
    return TagEntity(fields[3] as String,
        included: fields[4] as bool?,
        accountId: fields[5] as String?,
        published: fields[6] as bool?,
        id: fields[0] as String?,
        modified: fields[1] as int?,
        deleted: fields[2] as bool?);
  }

  @override
  int writeFields(BinaryWriter writer, TagEntity obj) {
    var index = super.writeFields(writer, obj);
    writer
      ..writeByte(index++)
      ..write(obj.text)
      ..writeByte(index++)
      ..write(obj.included)
      ..writeByte(index++)
      ..write(obj.accountId)
      ..writeByte(index++)
      ..write(obj.published);
    return index;
  }
}
