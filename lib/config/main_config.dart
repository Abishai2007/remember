import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:logging/logging.dart';
import 'package:path_provider/path_provider.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/text_to_speech/tts_handler.dart';
import 'package:remem_me/services/home_widget_service.dart';
import 'package:remem_me/services/notification_service.dart';
import 'package:remem_me/services/replication_service.dart';
import 'package:remem_me/services/replicator.dart';
import 'package:remem_me/services/tts_service.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:remem_me/widgets/zoom/zoom_cubit.dart';
import 'package:repository/repository.dart';

import '../app.dart';
import '../models/models.dart';
import '../routers/routers.dart';
import '../update_home_widget_task.dart';
import 'config.dart';

Future<void> mainConfig() async {
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  setupLog();
  String? storagePath;
  if (!kIsWeb) {
    var appDir = await getApplicationDocumentsDirectory();
    storagePath = appDir.path;
    HiveUtil.init(storagePath);
    Hive.registerAdapter<Verse>(VerseAdapter()); // #10
    if (Platform.isAndroid) {
      HomeWidgetTask.schedule(storagePath);
      await _installCertificate('lets-encrypt-r3.pem');
      await _installCertificate('bskorea-or-kr.pem');
      HttpOverrides.global = AppHttpOverrides(); // replaces lets-encrypt-r3.pem
    }
  }
  di.registerSingleton(TtsService());
  di.registerSingleton(await AudioService.init<TtsHandler>(
    builder: () => TtsHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'me.remem.app.channel.tts',
      androidNotificationChannelName: 'Remember Me Text-to-Speech',
      androidNotificationIcon: 'drawable/ic_notification',
      androidNotificationOngoing: true,
    ),
  ));
  if (!kIsWeb) await NotificationService().init();
  di.registerFactory<http.Client>(() => http.Client());
  di.registerSingleton<Settings>(await Settings().init());
  di.registerSingleton<HomeWidgetService>(HomeWidgetService());
  Bloc.observer = SimpleBlocObserver();
  di.registerSingleton(ZoomCubit());
  await registerServices();
  runApp(App(key: UniqueKey()));
}

Future<void> registerServices() async {
  registerConnectionBlocs();
  di.registerSingleton(AuthService());
  di.registerSingleton(UserService());
  registerRepositoriesHttp();
  if (kIsWeb) {
    registerRepositoriesWeb();
  } else {
    registerRepositoriesHive();
    registerRepositoriesMobile();
  }
  registerEntitiesBlocs();
  if (!kIsWeb) registerReplicators();
  registerVersesBlocs();
  di.registerSingleton<HomeFlashcardBloc>(HomeFlashcardBloc());
  di.registerSingleton(VerseService());
  di.registerSingleton(MessageService());
}

Future<void> initApp() async {
  runApp(App(key: UniqueKey()));
}

void registerConnectionBlocs() {
  di.registerSingleton<CurrentAccount>(CurrentAccount());
  di.registerSingleton<ConnectivityCubit>(ConnectivityCubit());
  di.registerSingleton<UserBloc>(UserBloc());
  di.registerSingleton<AuthBloc>(AuthBloc());
  di.registerSingleton<ReplicationBloc>(ReplicationBloc());
  di.registerSingleton<NavigationCubit>(NavigationCubit());
  di.registerSingleton<TabBloc>(TabBloc());
  di.registerSingleton<TranscriptionCubit>(TranscriptionCubit());
}

void registerEntitiesBlocs() {
  di.registerSingleton<AccountsBloc>(AccountsBloc());
  di.registerSingleton<VersesBloc>(VersesBloc());
  di.registerSingleton<TagsBloc>(TagsBloc());
  di.registerSingleton<ScoresBloc>(ScoresBloc());
  di.registerSingleton<UndoBloc>(UndoBloc());
}

void registerVersesBlocs() {
  di.registerSingleton<TaggedVersesBloc>(TaggedVersesBloc());
  di.registerSingleton<FilteredVersesBloc>(FilteredVersesBloc());
  di.registerSingleton<OrderedVersesNewBloc>(OrderedVersesNewBloc());
  di.registerSingleton<OrderedVersesDueBloc>(OrderedVersesDueBloc());
  di.registerSingleton<OrderedVersesKnownBloc>(OrderedVersesKnownBloc());
  di.registerSingleton<OrderedVersesAllBloc>(OrderedVersesAllBloc());
}

void registerRepositoriesHttp() {
  di.registerSingleton<EntitiesRepositoryHttp<AccountEntity>>(
      AccountsRepositoryHttp());
  di.registerSingleton<EntitiesRepositoryHttp<VerseEntity>>(
      VersesRepositoryHttp());
  di.registerSingleton<EntitiesRepositoryHttp<TagEntity>>(TagsRepositoryHttp());
  di.registerSingleton<EntitiesRepositoryHttp<ScoreEntity>>(
      ScoresRepositoryHttp());
}

void registerRepositoriesHive() {
  if (!di.isRegistered<Queues>()) di.registerSingleton<Queues>(Queues());
  if (!di.isRegistered<EntitiesRepositoryHive<AccountEntity>>()) {
    di.registerSingleton<EntitiesRepositoryHive<AccountEntity>>(
        AccountsRepositoryHive());
  }
  if (!di.isRegistered<EntitiesRepositoryHive<VerseEntity>>()) {
    di.registerSingleton<EntitiesRepositoryHive<VerseEntity>>(
        VersesRepositoryHive());
  }
  if (!di.isRegistered<EntitiesRepositoryHive<TagEntity>>()) {
    di.registerSingleton<EntitiesRepositoryHive<TagEntity>>(
        TagsRepositoryHive());
  }
  if (!di.isRegistered<EntitiesRepositoryHive<ScoreEntity>>()) {
    di.registerSingleton<EntitiesRepositoryHive<ScoreEntity>>(
        ScoresRepositoryHive());
  }
}

void registerRepositoriesWeb() {
  di.registerSingleton<EntitiesRepository<AccountEntity>>(
      di<EntitiesRepositoryHttp<AccountEntity>>());
  di.registerSingleton<EntitiesRepository<VerseEntity>>(
      di<EntitiesRepositoryHttp<VerseEntity>>());
  di.registerSingleton<EntitiesRepository<TagEntity>>(
      di<EntitiesRepositoryHttp<TagEntity>>());
  di.registerSingleton<EntitiesRepository<ScoreEntity>>(
      di<EntitiesRepositoryHttp<ScoreEntity>>());
}

void registerRepositoriesMobile() {
  onUpdate() => di<ReplicationBloc>().add(const RplQueued());
  di.registerSingleton<EntitiesRepository<AccountEntity>>(
      AccountsRepositoryRpl(onUpdate: onUpdate));
  di.registerSingleton<EntitiesRepository<VerseEntity>>(
      VersesRepositoryRpl(onUpdate: onUpdate));
  di.registerSingleton<EntitiesRepository<TagEntity>>(
      TagsRepositoryRpl(onUpdate: onUpdate));
  di.registerSingleton<EntitiesRepository<ScoreEntity>>(ScoresRepositoryRpl());
}

void registerReplicators() {
  ReplicationService().register(
      AccountEntity,
      Replicator<AccountEntity, AccountEntity>(
          AccountEntity, di<AccountsBloc>()));
  ReplicationService().register(VerseEntity,
      Replicator<VerseEntity, Verse>(VerseEntity, di<VersesBloc>()));
  ReplicationService().register(
      TagEntity, Replicator<TagEntity, TagEntity>(TagEntity, di<TagsBloc>()));
  ReplicationService().register(ScoreEntity,
      Replicator<ScoreEntity, ScoreEntity>(ScoreEntity, di<ScoresBloc>()));
}

void setupLog() {
  Logger.root.level = Level.FINE; // defaults to Level.INFO
  final DateFormat logFormatter = DateFormat('HH:mm:ss.SSS');
  Logger.root.onRecord.listen((record) {
    debugPrint(
        '${record.level.name} | ${logFormatter.format(record.time)} | ${record.message}');
  });
}

Future<void> _installCertificate(String filename) async {
  // https://stackoverflow.com/questions/69511057/flutter-on-android-7-certificate-verify-failed-with-letsencrypt-ssl-cert-after-s
  ByteData data = await PlatformAssetBundle().load('assets/ca/$filename');
  SecurityContext.defaultContext
      .setTrustedCertificatesBytes(data.buffer.asUint8List());
}
