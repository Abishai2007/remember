import 'package:hive/hive.dart';
import 'package:repository_core/repository_core.dart';
import 'package:repository_hive/src/model_adapters/entity_adapter.dart';

class TagAdapter extends EntityAdapter<Tag> {
  @override
  final typeId = 1;


  @override
  Tag create(Map<int, dynamic> fields) {
    return Tag(fields[0] as String, id: fields[1]);
  }


  @override
  void write(BinaryWriter writer, Tag obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.text)
      ..writeByte(1)
      ..write(obj.id);
  }

}
