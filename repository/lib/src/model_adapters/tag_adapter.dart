import 'package:hive/hive.dart';

import '../../repository.dart';

class TagAdapter extends EntityAdapter<TagEntity> {
  @override
  final int typeId;

  TagAdapter(this.typeId);

  @override
  TagEntity create(List fields) {
    return TagEntity(fields[3] as String,
        included: fields[4] as bool?,
        accountId: fields[5] as int,
        published: fields[6] as bool,
        id: fields[0] as int,
        modified: fields[1] as int,
        deleted: fields[2] as bool);
  }

  @override
  int writeFields(BinaryWriter writer, TagEntity obj) {
    var index = super.writeFields(writer, obj);
    for(var value in [obj.text, obj.included, obj.accountId, obj.published]) {
      writeField(writer, index++, value);
    }
    return index;
  }
}
