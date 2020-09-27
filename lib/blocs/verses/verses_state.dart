// Copyright 2018 The Flutter Architecture Sample Authors. All rights reserved.
// Use of this source code is governed by the MIT license that can be found
// in the LICENSE file.

import 'package:equatable/equatable.dart';
import 'package:remem_me/models/models.dart';

abstract class VersesState extends Equatable {
  const VersesState();

  @override
  List<Object> get props => [];
}

class VersesLoading extends VersesState {}

class VersesLoaded extends VersesState {
  final List<Verse> verses;

  const VersesLoaded([this.verses = const []]);

  @override
  List<Object> get props => [verses];

  @override
  String toString() => 'VersesLoaded { verses: $verses }';
}

class VersesNotLoaded extends VersesState {}
