library app_core;

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

export 'src/widgets/snack_bar.dart';
export 'src/services/message_service.dart';
export 'src/services/date_service.dart';
export 'src/models/progress.dart';
export 'src/models/message_exception.dart';
export 'src/l10n.dart';

final injector = GetIt.instance;
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

