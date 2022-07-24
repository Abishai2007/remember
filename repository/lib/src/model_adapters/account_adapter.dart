import 'package:hive/hive.dart';
import 'package:repository/repository.dart';

import '../../repository.dart';

class AccountAdapter extends EntityAdapter<AccountEntity> {
  @override
  final int typeId;

  AccountAdapter(this.typeId);

  @override
  int get numOfFields => super.numOfFields + 16;

  @override
  AccountEntity create(List fields) {
    return AccountEntity(readField<String>(fields, 3, ''),
        language: readField<String>(fields, 4, 'en'),
        langRef: readField<String>(fields, 5, readField<String>(fields, 4, 'en')),
        reviewFrequency: readField<double>(fields, 6, 2.0),
        reviewLimit: readField<int>(fields, 7, 0),
        dailyGoal: readField<int>(fields, 8, 0),
        canon: readEnum<Canon>(Canon.values, fields, 9),
        orderNew: readEnum<VerseOrder>(VerseOrder.values, fields, 10),
        orderDue: readEnum<VerseOrder>(VerseOrder.values, fields, 11),
        orderKnown: readEnum<VerseOrder>(VerseOrder.values, fields, 12),
        orderAll: readEnum<VerseOrder>(VerseOrder.values, fields, 13),
        importedDecks: readField<List<int>>(fields, 14, []),
        referenceIncluded: readField<bool>(fields, 15, false),
        topicPreferred: readField<bool>(fields, 16, false),
        defaultSource: readField<String?>(fields, 17, null),
        fontType: readEnum<FontType>(FontType.values, fields, 18),
        id: readField<int?>(fields, 0, null),
        modified: readField<int?>(fields, 1, null), // todo: modifiedBy
        deleted: readField<bool?>(fields, 2, null));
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
      ..write(obj.canon.index)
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
      ..write(obj.defaultSource)
      ..writeByte(index++)
      ..write(obj.fontType.index);
    return index;
  }
}
