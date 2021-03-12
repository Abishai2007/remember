import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';

import '../../../message_core.dart';



class ProgressState extends Equatable {
  final int id;
  final Progress progress;

  ProgressState(this.id, this.progress);

  @override
  List<Object> get props => [id, progress];


  ProgressState copyWith({
    Map<int, Verse> progress,
    bool isSearchActive,
  }) {
    return ProgressState(
        id ?? this.id,
        progress ?? this.progress,
    );
  }


  @override
  String toString() => 'Progress { id: $id, progress: $progress }';
}

