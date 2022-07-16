import 'package:hive/hive.dart';
import 'package:repository/repository.dart';

import '../../repository.dart';

class AccountAdapter extends EntityAdapter<AccountEntity> {
  @override
  final int typeId;

  AccountAdapter(this.typeId);

  @override
  int get numOfFields => super.numOfFields + 15;

  @override
  AccountEntity create(Map<int, dynamic> fields) {
    return AccountEntity(fields[3] as String,
        language: fields[4] as String,
        langRef: fields[5] ?? fields[4] as String,
        reviewFrequency: fields[6] as double,
        reviewLimit: fields[7] as int,
        dailyGoal: fields[8] as int,
        canon: fields[9] as String,
        orderNew: VerseOrder.values[fields[10] as int],
        orderDue: VerseOrder.values[fields[11] as int],
        orderKnown: VerseOrder.values[fields[12] as int],
        orderAll: VerseOrder.values[fields[13] as int],
        importedDecks: (fields[14] as List<int>).toList(),
        referenceIncluded: fields[15] ?? false,
        topicPreferred: fields[16] ?? false,
        defaultSource: fields[17],
        id: fields[0] as int,
        modified: fields[1] as int,
        deleted: fields[2] as bool);
  }

  @override
  int writeFields(BinaryWriter writer, AccountEntity obj) {
    var index = super.writeFields(writer, obj);
    writer
      ..writeByte(index++)
      ..write(obj.name)
      ..writeByte(index++)
      ..write(obj.language)
      ..writeByte(index++)
      ..write(obj.langRef)
      ..writeByte(index++)
      ..write(obj.reviewFrequency)
      ..writeByte(index++)
      ..write(obj.reviewLimit)
      ..writeByte(index++)
      ..write(obj.dailyGoal)
      ..writeByte(index++)
      ..write(obj.canon)
      ..writeByte(index++)
      ..write(obj.orderNew.index)
      ..writeByte(index++)
      ..write(obj.orderDue.index)
      ..writeByte(index++)
      ..write(obj.orderKnown.index)
      ..writeByte(index++)
      ..write(obj.orderAll.index)
      ..writeByte(index++)
      ..write(obj.importedDecks)
      ..writeByte(index++)
      ..write(obj.referenceIncluded)
      ..writeByte(index++)
      ..write(obj.topicPreferred)
      ..writeByte(index++)
      ..write(obj.defaultSource);
    return index;
  }
}
