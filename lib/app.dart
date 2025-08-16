import 'dart:async';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_localized_locales/flutter_localized_locales.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:home_widget/home_widget.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/routers/deep_link_handler.dart';
import 'package:remem_me/services/box_manager_service.dart';
import 'package:remem_me/services/rating_service.dart';
import 'package:remem_me/widgets/zoom/zoom.dart';
import 'package:repository/repository.dart';

import 'paths/paths.dart';
import 'routers/routers.dart';
import 'theme.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> with WidgetsBindingObserver {
  static final _log = Logger('_AppState');

  StreamSubscription? _homeWidgetSubscription;

  @override
  void initState() {
    super.initState();
    
    // Update date immediately on app start to ensure blocs have current date
    // Note: Using unawaited to avoid making initState async
    DateService().updateToday();
    
    WidgetsBinding.instance.addObserver(this);
    if (!kIsWeb) {
      RatingService().countDownToRating();
      // Note: HomeWidget.setAppGroupId is now set earlier in main_config.dart
    }

    // Start background LazyBox preloading after initial UI render
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startBackgroundPreloading();
    });
  }

  /// Start background preloading of LazyBoxes after UI is ready
  /// This prevents ANR during startup while ensuring data is ready when needed
  void _startBackgroundPreloading() async {
    // Small delay to ensure initial UI is fully rendered
    await Future.delayed(const Duration(milliseconds: 100));

    try {
      await I<BoxManagerService>().startBackgroundPreloading();
      _log.info('Background LazyBox preloading initiated');
    } catch (e) {
      _log.warning('Failed to start background preloading: $e');
    }
  }

  @override
  Widget build(BuildContext ctx) {
    return ZoomDetector(
      child: ValueListenableBuilder<Box>(
          valueListenable:
              I<Settings>().listenable(keys: [Settings.THEME_MODE]),
          builder: (context, bx, wdg) {
            return MaterialApp.router(
              debugShowCheckedModeBanner: false,
              themeMode: I<Settings>()
                      .getEnum(Settings.THEME_MODE, ThemeMode.values) ??
                  ThemeMode.system,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              supportedLocales: TextUtil.appLocales,
              localizationsDelegates: const [
                L10n.delegate,
                LocaleNamesLocalizationsDelegate(),
                GlobalMaterialLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
              ],
              onGenerateTitle: (BuildContext ctx) =>
                  L10n.of(ctx).t8('App.name'),
              scaffoldMessengerKey: scaffoldMessengerKey,
              routerDelegate: OuterRouterDelegate(),
              routeInformationParser: AppRouteInformationParser(),
            );
          }),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    _log.fine('App.didChangeAppLifecycleState: $state');
    if (state == AppLifecycleState.resumed) {
      // Update date synchronously to ensure it completes before any navigation
      _log.fine('Updating date on app resume...');
      await DateService().updateToday();
      // Add delay to ensure date propagates to all BLoCs
      await Future.delayed(Duration(milliseconds: 200));
      _log.fine('Date update completed on resume');
      
      if (!kIsWeb) {
        RatingService().countDownToRating();
        if (I<AuthBloc>().state is AccessRemote) {
          if (I<ReplicationBloc>().state is ReplicationSuccess) {
            I<ReplicationBloc>().add(RplPolled());
          } else if (I<ReplicationBloc>().state is ReplicationDirty) {
            I<ReplicationBloc>().add(RplStarted());
          }
        }
      }
    }
  }

  @override
  void dispose() {
    _homeWidgetSubscription?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!kIsWeb && Platform.isAndroid) {
      _checkForDeepLinkLaunch();
      HomeWidget.widgetClicked.listen((uri) async {
        _log.fine('_AppState.widgetClicked $uri');
        await _launchedFromWidget(uri);
      });
    }
  }

  Future<void> _launchedFromWidget(Uri? uri) async {
    if (uri != null && uri.scheme == 'app') {
      _log.fine('_launchedFromWidget $uri');
      
      // Ensure date is current before widget navigation to prevent race condition
      _log.fine('Updating date before widget navigation...');
      await DateService().updateToday();
      
      // Trigger DateChanged event to refresh FilteredVersesBloc with current date
      // This ensures verses are re-categorized (KNOWN -> DUE) after date change
      _log.fine('Triggering DateChanged event for BLoC refresh...');
      I<FilteredVersesBloc>().add(DateChanged(DateService().today));
      
      // Allow time for BLoC refresh to complete
      await Future.delayed(Duration(milliseconds: 500));
      
      if (HomePath.matches(uri)) {
        _log.fine('Navigating to path from widget: $uri');
        I<NavigationCubit>().go(HomePath.fromUri(uri), propagates: false);
      }
    }
  }

  void _checkForDeepLinkLaunch() {
    DeepLinkHandler.initiallyLaunchedFromDeepLink().then((uri) {
      _log.fine('_AppState.initiallyLaunchedFromHomeWidget $uri');
      _launchedFromDeepLink(uri);
    });
  }

  void _launchedFromDeepLink(Uri? uri) {
    if (uri != null && uri.authority == 'web.remem.me') {
      _log.fine('_launchedFromDeepLink $uri');
      I<NavigationCubit>().go(AppRoutePath.fromUri(uri), propagates: true);
    }
  }
}
