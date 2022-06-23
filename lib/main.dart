import 'dart:convert';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider_android/path_provider_android.dart';
import 'package:path_provider_ios/path_provider_ios.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/file/file_cubit.dart';
import 'package:remem_me/blocs/text_to_speech/tts_handler.dart';
import 'package:remem_me/blocs/undo/undo_bloc.dart';
import 'package:remem_me/services/home_widget_service.dart';
import 'package:remem_me/services/notification_service.dart';
import 'package:remem_me/services/replication_service.dart';
import 'package:remem_me/services/replicator.dart';
import 'package:repository/repository.dart';
import 'package:time_machine/time_machine.dart';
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
  if (!kIsWeb) await NotificationService().init();
  inject.registerFactory<http.Client>(() => http.Client());
  inject.registerSingleton<Settings>(await Settings().init());
  inject.registerSingleton<HomeWidgetService>(HomeWidgetService());
  await registerServices();
  initApp();
}

Future<void> registerServices() async {
  registerConnectionBlocs();
  registerRepositoriesHttp();
  if (kIsWeb) {
    registerRepositoriesWeb();
  } else {
    registerRepositoriesHive();
    registerRepositoriesMobile();
  }
  registerEntitiesBlocs();
  if (!kIsWeb) registerReplicators();
  if (!kIsWeb) inject.registerLazySingleton(() => FileCubit());
}

Future<void> initApp() async {
  // We can set a Bloc's observer to an instance of `SimpleBlocObserver`.
  // This will allow us to handle all transitions and errors in SimpleBlocObserver.
  BlocOverrides.runZoned(() {
    runApp(App(key: UniqueKey()));
  }, blocObserver: SimpleBlocObserver());
}

void registerConnectionBlocs() {
  inject.registerSingleton<CurrentAccount>(CurrentAccount());
  inject.registerSingleton<ConnectivityCubit>(ConnectivityCubit());
  inject.registerSingleton<AuthBloc>(AuthBloc());
  inject.registerSingleton<ReplicationBloc>(ReplicationBloc());
}

void registerEntitiesBlocs() {
  inject.registerSingleton<AccountsBloc>(AccountsBloc());
  inject.registerSingleton<VersesBloc>(VersesBloc());
  inject.registerSingleton<TagsBloc>(TagsBloc());
  inject.registerSingleton<ScoresBloc>(ScoresBloc());
  inject.registerSingleton<UndoBloc>(UndoBloc());
}

void registerRepositoriesHttp() {
  inject.registerSingleton<EntitiesRepositoryHttp<AccountEntity>>(
      AccountsRepositoryHttp());
  inject.registerSingleton<EntitiesRepositoryHttp<VerseEntity>>(
      VersesRepositoryHttp());
  inject.registerSingleton<EntitiesRepositoryHttp<TagEntity>>(
      TagsRepositoryHttp());
  inject.registerSingleton<EntitiesRepositoryHttp<ScoreEntity>>(
      ScoresRepositoryHttp());
}

void registerRepositoriesHive() {
  if (!inject.isRegistered<Queues>())
    inject.registerSingleton<Queues>(Queues());
  if (!inject.isRegistered<EntitiesRepositoryHive<AccountEntity>>())
    inject.registerSingleton<EntitiesRepositoryHive<AccountEntity>>(
        AccountsRepositoryHive());
  if (!inject.isRegistered<EntitiesRepositoryHive<VerseEntity>>())
    inject.registerSingleton<EntitiesRepositoryHive<VerseEntity>>(
        VersesRepositoryHive());
  if (!inject.isRegistered<EntitiesRepositoryHive<TagEntity>>())
    inject.registerSingleton<EntitiesRepositoryHive<TagEntity>>(
        TagsRepositoryHive());
  if (!inject.isRegistered<EntitiesRepositoryHive<ScoreEntity>>())
    inject.registerSingleton<EntitiesRepositoryHive<ScoreEntity>>(
        ScoresRepositoryHive());
}

void registerRepositoriesWeb() {
  inject.registerSingleton<EntitiesRepository<AccountEntity>>(
      inject.get<EntitiesRepositoryHttp<AccountEntity>>());
  inject.registerSingleton<EntitiesRepository<VerseEntity>>(
      inject.get<EntitiesRepositoryHttp<VerseEntity>>());
  inject.registerSingleton<EntitiesRepository<TagEntity>>(
      inject.get<EntitiesRepositoryHttp<TagEntity>>());
  inject.registerSingleton<EntitiesRepository<ScoreEntity>>(
      inject.get<EntitiesRepositoryHttp<ScoreEntity>>());
}

void registerRepositoriesMobile() {
  final onUpdate = () => inject.get<ReplicationBloc>().add(RplQueued());
  inject.registerSingleton<EntitiesRepository<AccountEntity>>(
      AccountsRepositoryRpl(onUpdate: onUpdate));
  inject.registerSingleton<EntitiesRepository<VerseEntity>>(
      VersesRepositoryRpl(onUpdate: onUpdate));
  inject.registerSingleton<EntitiesRepository<TagEntity>>(
      TagsRepositoryRpl(onUpdate: onUpdate));
  inject.registerSingleton<EntitiesRepository<ScoreEntity>>(
      ScoresRepositoryRpl());
}

void registerReplicators() {
  ReplicationService().register(AccountEntity,
      Replicator<AccountEntity>(AccountEntity, inject.get<AccountsBloc>()));
  ReplicationService().register(VerseEntity,
      Replicator<VerseEntity>(VerseEntity, inject.get<VersesBloc>()));
  ReplicationService().register(
      TagEntity, Replicator<TagEntity>(TagEntity, inject.get<TagsBloc>()));
  ReplicationService().register(ScoreEntity,
      Replicator<ScoreEntity>(ScoreEntity, inject.get<ScoresBloc>()));
}
