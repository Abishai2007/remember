export 'navigation_accounts.dart';
export 'navigation_drawer.dart';
export 'navigation_menu.dart';
export 'navigation_tags.dart';
export 'navigation_accounts.dart';

import 'package:beamer/beamer.dart';
import 'package:flutter/material.dart';

abstract class Navigation {
  bool get poppable;
  GlobalKey<BeamerState> get beamer;
}