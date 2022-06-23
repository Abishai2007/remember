import 'package:equatable/equatable.dart';

abstract class FileState extends Equatable {
  @override
  List<Object?> get props => [];
}

class InitialFileState extends FileState {}

class FileProgress extends FileState {
  final int i;

  FileProgress(this.i);
}
