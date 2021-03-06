import 'package:equatable/equatable.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/models/verse.dart';
import 'package:repository_core/repository_core.dart';

class CollectionVersesState extends Equatable {
  final List<Verse> verses;
  final FetchStatus status;

  const CollectionVersesState({this.status = FetchStatus.INITIAL, this.verses = const []});

  @override
  List<Object> get props => [status, verses];
}