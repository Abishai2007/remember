import 'package:hive/hive.dart';
import 'package:repository_core/repository_core.dart';
import 'package:repository_hive/src/model_adapters/entity_adapter.dart';

class TagAdapter extends EntityAdapter<Tag> {
  @override
  final typeId = 1;

  @override
  int get numOfFields => super.numOfFields + 1;


  @override
  Tag create(Map<int, dynamic> fields) {
    return Tag(fields[1] as String, id: fields[0]);
  }


  @override
  int writeFields(BinaryWriter writer, Tag obj) {
    var index = super.writeFields(writer, obj);
    writer
      ..writeByte(index++)
      ..write(obj.text);
    return index;
  }

}
