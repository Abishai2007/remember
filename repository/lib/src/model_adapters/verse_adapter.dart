import 'package:hive/hive.dart';

import '../../repository.dart';

class VerseAdapter extends EntityAdapter<VerseEntity> {
  @override
  final int typeId;

  VerseAdapter(this.typeId);

  @override
  VerseEntity create(List fields) {
    return VerseEntity(fields[3], fields[4],
        source: fields[5],
        topic: fields[6],
        image: fields[7],
        commit: fields[8],
        review: fields[9],
        level: fields[10],
        tags: fields[11] != null ? Map<int, String?>.from(fields[11]) : {},
        accountId: fields[12],
        id: fields[0] as int,
        modified: fields[1] as int,
        deleted: fields[2] as bool);
  }

  @override
  int writeFields(BinaryWriter writer, VerseEntity obj) {
    var index = super.writeFields(writer, obj);
    for (var value in [
      obj.reference,
      obj.passage,
      obj.source,
      obj.topic,
      obj.image,
      obj.commit,
      obj.review,
      obj.level,
      obj.tags,
      obj.accountId,
    ]) {
      writeField(writer, index++, value);
    }
    return index;
  }
}
