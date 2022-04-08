import 'dart:convert';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:path_provider_android/path_provider_android.dart';
import 'package:path_provider_ios/path_provider_ios.dart';
import 'package:provider/provider.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/text_to_speech/tts_handler.dart';
import 'package:remem_me/services/notification_service.dart';
import 'package:remem_me/services/replication_service.dart';
import 'package:repository/repository.dart';
import 'package:workmanager/workmanager.dart';
import 'package:http/http.dart' as http;

import 'app.dart';
import 'models/replicator.dart';
import 'routers/routers.dart';

final injector = GetIt.instance;

/// Used for Background Updates using Workmanager Plugin
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    print('Workmanager().executeTask()');
    print('taskName: $taskName');
    print('inputData: ${jsonEncode(inputData)}');

    // todo: replace plugin registrations with DartPluginRegistrant.ensureInitialized()
    // https://github.com/flutter/flutter/issues/99155#issuecomment-1060956399
    if (Platform.isAndroid) PathProviderAndroid.registerWith();
    if (Platform.isIOS) PathProviderIOS.registerWith();
    return Future.value(
        false); // return true if background execution successful
  });
}

Future<void> main() async {
  injector.registerFactory<http.Client>(() => http.Client());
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
    runApp(_topLevelProviders(child: App()));
  }, blocObserver: SimpleBlocObserver());
}

/// Provide top level blocs here, others in routes
Widget _topLevelProviders({required Widget child}) {
  return MultiBlocProvider(
      providers: [
        BlocProvider(create: _authBloc),
        BlocProvider(create: (_) => ConnectivityCubit()),
      ],
      child: BlocProvider(
          create: _replicationBloc,
          child: Provider(
              create: (ctx) => HttpService(),
              child: MultiRepositoryProvider(
                  providers: [
                    RepositoryProvider<AccountsRepository>(
                        create: _accountsRepo),
                    RepositoryProvider<VersesRepository>(create: _versesRepo),
                    RepositoryProvider<TagsRepository>(create: _tagsRepo),
                  ],
                  child: BlocProvider(
                    create: _accountsBloc,
                    child: MultiBlocProvider(
                      providers: [
                        BlocProvider(
                          lazy: false,
                          create: _versesBloc,
                        ),
                        BlocProvider(
                          lazy: false,
                          create: _tagsBloc,
                        ),
                        BlocProvider(
                          lazy: false,
                          create: _scoresBloc,
                        ),
                        //BlocProvider(
                        //  create: _ttsBloc,
                        //),
                      ],
                      child: BlocProvider<TaggedVersesBloc>(
                          create: _taggedVersesBloc, child: child),
                    ),
                  )))));
}

TaggedVersesBloc _taggedVersesBloc(ctx) => TaggedVersesBloc(
    versesBloc: BlocProvider.of<VersesBloc>(ctx),
    tagsBloc: BlocProvider.of<TagsBloc>(ctx));

TagsRepository _tagsRepo(BuildContext ctx) {
  final httpRepo =
      TagsRepositoryHttp(ctx.read<AuthBloc>().service, ctx.read<HttpService>());
  return kIsWeb
      ? httpRepo
      : TagsRepositoryRpl(TagsRepositoryHive(), httpRepo,
          onUpdate: () => ctx
              .read<ReplicationBloc>()
              .add(RplQueued())); // todo: don't update on login
}

AccountsRepository _accountsRepo(BuildContext ctx) {
  return AccountsRepositoryHttp(
      ctx.read<AuthBloc>().service, ctx.read<HttpService>());
}

VersesRepository _versesRepo(BuildContext ctx) {
  final httpRepo = VersesRepositoryHttp(
      ctx.read<AuthBloc>().service, ctx.read<HttpService>());
  return kIsWeb
      ? httpRepo
      : VersesRepositoryRpl(VersesRepositoryHive(), httpRepo,
          onUpdate: () => ctx.read<ReplicationBloc>().add(RplQueued()));
}

ScoresBloc _scoresBloc(BuildContext ctx) {
  final httpRepo = ScoresRepositoryHttp(
      ctx.read<AuthBloc>().service, ctx.read<HttpService>());
  final bloc = ScoresBloc(
      scoresRepository: kIsWeb
          ? httpRepo
          : ScoresRepositoryRpl(ScoresRepositoryHive(), httpRepo,
              onUpdate: () => ctx.read<ReplicationBloc>().add(RplQueued())),
      accountsBloc: BlocProvider.of<AccountsBloc>(ctx));
  if (!kIsWeb)
    ReplicationService()
        .register(ScoreEntity, Replicator<ScoreEntity>(ScoreEntity, bloc));
  return bloc;
}

TagsBloc _tagsBloc(BuildContext ctx) {
  final bloc = TagsBloc(
      tagsRepository: RepositoryProvider.of<TagsRepository>(ctx),
      accountsBloc: BlocProvider.of<AccountsBloc>(ctx));
  if (!kIsWeb)
    ReplicationService()
        .register(TagEntity, Replicator<TagEntity>(TagEntity, bloc));
  return bloc;
}

VersesBloc _versesBloc(BuildContext ctx) {
  final bloc = VersesBloc(
      versesRepository: RepositoryProvider.of<VersesRepository>(ctx),
      accountsBloc: BlocProvider.of<AccountsBloc>(ctx));
  if (!kIsWeb)
    ReplicationService()
        .register(VerseEntity, Replicator<VerseEntity>(VerseEntity, bloc));
  return bloc;
}

AccountsBloc _accountsBloc(BuildContext ctx) {
  final bloc = AccountsBloc(
      authBloc: BlocProvider.of<AuthBloc>(ctx),
      rplBloc: BlocProvider.of<ReplicationBloc>(ctx),
      connectivityBloc: BlocProvider.of<ConnectivityCubit>(ctx),
      accountsRepository: RepositoryProvider.of<AccountsRepository>(ctx));
  if (!kIsWeb)
    ReplicationService().register(
        AccountEntity, Replicator<AccountEntity>(AccountEntity, bloc));
  return bloc;
}

AuthBloc _authBloc(BuildContext ctx) =>
    AuthBloc()..add(AuthLoadedFromSettings());

ReplicationBloc _replicationBloc(BuildContext ctx) =>
    ReplicationBloc(BlocProvider.of<AuthBloc>(ctx));

// TtsBloc _ttsBloc(BuildContext ctx) =>
//    TtsBloc();
