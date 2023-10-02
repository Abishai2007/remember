import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:remem_me/routers/routers.dart';

class ZoomCubit extends Cubit<double> {
  final double _baseScaleFactor = 1.0;

  ZoomCubit() : super(1.0);

  void start() {
    emit(_baseScaleFactor);
  }

  Future<void> update(ScaleUpdateDetails details) async {
    emit(_baseScaleFactor * details.scale);
  }

}
