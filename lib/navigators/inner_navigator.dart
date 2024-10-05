import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:repository/repository.dart';

import '../blocs/blocs.dart';
import '../models/models.dart';
import '../routers/routers.dart';
import '../screens/screens.dart';
import 'navigators.dart';

abstract class InnerNavigator extends StatelessWidget {
  final NavigationCubit nav = di<NavigationCubit>();
  final void Function() onNotify;
  final Key navigatorKey;

  InnerNavigator(this.navigatorKey, {super.key, required this.onNotify});

  bool popPage(Route route, result) {
    onNotify();
    return route.didPop(result);
  }
}
