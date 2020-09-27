// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';

abstract class VersesEvent extends Equatable {
  const VersesEvent();

  @override
  List<Object> get props => [];
}

class LoadVerses extends VersesEvent {}

class AddVerse extends VersesEvent {
  final Verse verse;

  const AddVerse(this.verse);

  @override
  List<Object> get props => [verse];

  @override
  String toString() => 'AddVerse { verse: $verse }';
}

class UpdateVerse extends VersesEvent {
  final Verse updatedVerse;

  const UpdateVerse(this.updatedVerse);

  @override
  List<Object> get props => [updatedVerse];

  @override
  String toString() => 'UpdateVerse { updatedVerse: $updatedVerse }';
}

class DeleteVerse extends VersesEvent {
  final Verse verse;

  const DeleteVerse(this.verse);

  @override
  List<Object> get props => [verse];

  @override
  String toString() => 'DeleteVerse { verse: $verse }';
}

class ClearCompleted extends VersesEvent {}

class ToggleAll extends VersesEvent {}
