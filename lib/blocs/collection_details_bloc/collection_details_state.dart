import 'package:equatable/equatable.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/models/verse.dart';
import 'package:repository_core/repository_core.dart';

class CollectionDetailsState<T extends Entity> extends Equatable {
  final Collection collection;
  final List<Verse> verses;
  final FetchStatus status;

  const CollectionDetailsState(this.collection, {this.status = FetchStatus.INITIAL, this.verses = const []});

  @override
  List<Object> get props => [collection, status, verses];
}