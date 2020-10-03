// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'package:equatable/equatable.dart';
import 'package:repository_core/repository_core.dart';

abstract class VersesEvent extends Equatable {
  const VersesEvent();

  @override
  List<Object> get props => [];
}

class VersesLoaded extends VersesEvent {}

class VerseAdded extends VersesEvent {
  final Verse verse;

  const VerseAdded(this.verse);

  @override
  List<Object> get props => [verse];

  @override
  String toString() => 'VerseAdded { verse: $verse }';
}

class VerseUpdated extends VersesEvent {
  final Verse verse;

  const VerseUpdated(this.verse);

  @override
  List<Object> get props => [verse];

  @override
  String toString() => 'VerseUpdated { verse: $verse }';
}

class VerseDeleted extends VersesEvent {
  final Verse verse;

  const VerseDeleted(this.verse);

  @override
  List<Object> get props => [verse];

  @override
  String toString() => 'VerseDeleted { verse: $verse }';
}

class ClearCompleted extends VersesEvent {}

class ToggleAll extends VersesEvent {}
