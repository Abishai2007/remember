import 'package:hive/hive.dart';
import 'package:repository_core/repository_core.dart';
import 'package:repository_hive/src/model_adapters/entity_adapter.dart';

class VerseAdapter extends EntityAdapter<Verse> {
  @override
  final typeId = 0;

  @override
  int get numOfFields => super.numOfFields + 7;


  @override
  Verse create(Map<int, dynamic> fields) {
    return Verse(fields[1], fields[2],
        source: fields[3],
        topic: fields[4],
        commit: fields[5],
        review: fields[6],
        tags: fields[7] != null ? Map<int, String>.from(fields[7]) : {},
        id: fields[0]);
  }


  @override
  int writeFields(BinaryWriter writer, Verse obj) {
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
      ..write(obj.commit)
      ..writeByte(index++)
      ..write(obj.review)
      ..writeByte(index++)
      ..write(obj.tags);
    return index;
  }
}