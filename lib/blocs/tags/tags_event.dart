import 'package:remem_me/blocs/entities/entities.dart';
import 'package:repository/repository.dart';

class TagCustomized extends EntitiesEvent<TagEntity> {
  final TagEntity tag;

  const TagCustomized(this.tag);

  @override
  List<Object?> get props => [tag];

  @override
  String toString() => 'TagCustomized { tag: $tag }';
}

