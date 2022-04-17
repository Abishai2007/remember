import 'dart:convert';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider_android/path_provider_android.dart';
import 'package:path_provider_ios/path_provider_ios.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/text_to_speech/tts_handler.dart';
import 'package:remem_me/services/notification_service.dart';
import 'package:repository/repository.dart';
import 'package:workmanager/workmanager.dart';

import 'app.dart';
import 'blocs/current_account/current_account.dart';
import 'routers/routers.dart';

/// Used for Background Updates using Workmanager Plugin
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    print('Workmanager().executeTask()');
    print('taskName: $taskName');
    print('inputData: ${jsonEncode(inputData)}');

    // todo: injections

    // todo: replace plugin registrations with DartPluginRegistrant.ensureInitialized()
    // https://github.com/flutter/flutter/issues/99155#issuecomment-1060956399
    if (Platform.isAndroid) PathProviderAndroid.registerWith();
    if (Platform.isIOS) PathProviderIOS.registerWith();
    return Future.value(
        false); // return true if background execution successful
  });
}

Future<void> main() async {
  inject.registerFactory<http.Client>(() => http.Client());
  inject.registerSingleton<Settings>(await Settings().init());
  inject.registerSingleton<CurrentAccount>(await CurrentAccount().init());

  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  // await Workmanager().initialize(callbackDispatcher, isInDebugMode: kDebugMode);
  await AudioService.init(
    builder: () => TtsHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'me.remem.app.channel.tts',
      androidNotificationChannelName: 'Remember Me Text-to-Speech',
      androidNotificationIcon: 'drawable/ic_notification',
      androidNotificationOngoing: true,
    ),
  );
  if (!kIsWeb) NotificationService().init();
  initApp();
}

Future<void> initApp() async {

  // We can set a Bloc's observer to an instance of `SimpleBlocObserver`.
  // This will allow us to handle all transitions and errors in SimpleBlocObserver.
  BlocOverrides.runZoned(() {
    runApp(App(key: UniqueKey()));
  }, blocObserver: SimpleBlocObserver());
}