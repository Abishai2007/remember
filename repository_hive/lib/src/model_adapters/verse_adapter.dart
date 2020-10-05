import 'package:hive/hive.dart';
import 'package:verses_repository_core/verses_repository_core.dart';

class VerseAdapter extends TypeAdapter<Verse> {
  @override
  final typeId = 0;

  @override
  Verse read(BinaryReader reader) {
    return Verse(reader.read());
  }

  @override
  void write(BinaryWriter writer, Verse obj) {
    writer.write(obj.name);
  }
}