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
    _log.info('App lifecycle changed to: $state, timestamp: ${DateTime.now().millisecondsSinceEpoch}');
    
    // Log navigation state during lifecycle changes
    final currentRoute = I<NavigationCubit>().state;
    _log.info('Current NavigationCubit state during $state: ${currentRoute.runtimeType}');
    
    if (state == AppLifecycleState.inactive) {   // hidden -> inactive
      _log.info('App going inactive - current route: ${currentRoute.runtimeType}');
      DateService().updateToday();
    }
    if (state == AppLifecycleState.resumed) {
      _log.info('App resumed - restoring route: ${currentRoute.runtimeType}');
      DateService().updateToday();
      
      // Schedule a check to see if route changes during restoration
      Future.delayed(Duration(milliseconds: 50), () {
        final restoredRoute = I<NavigationCubit>().state;
        _log.info('Route after restoration: ${restoredRoute.runtimeType}');
        if (currentRoute.runtimeType != restoredRoute.runtimeType) {
          _log.warning('Route changed during app resume: ${currentRoute.runtimeType} -> ${restoredRoute.runtimeType}');
        }
      });
      
      if (!kIsWeb) {
        RatingService().countDownToRating();
        if (I<AuthBloc>().state is AccessRemote) {
          final replState = I<ReplicationBloc>().state;
          if (replState is ReplicationSuccess) {
            I<ReplicationBloc>().add(RplPolled());
          } else if (replState is ReplicationDirty) {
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
      HomeWidget.widgetClicked.listen((uri) {
        _log.fine('_AppState.widgetClicked $uri');
        _launchedFromWidget(uri);
      });
    }
  }

  void _launchedFromWidget(Uri? uri) {
    if (uri != null && uri.scheme == 'app') {
      _log.info('Widget clicked - URI: $uri, timestamp: ${DateTime.now().millisecondsSinceEpoch}');
      
      // Log current navigation state
      final currentRoute = I<NavigationCubit>().state;
      _log.info('Current NavigationCubit state before widget nav: ${currentRoute.runtimeType}');
      
      // Log HomeFlashcardBloc state
      final flashcardState = I<HomeFlashcardBloc>().state;
      _log.info('HomeFlashcardBloc state before widget nav: ${flashcardState.runtimeType}');
      
      if (I<HomeFlashcardBloc>().state is FlashcardRun) {
        I<HomeFlashcardBloc>().add(FlashcardCancelled());
        _log.info('Cancelled FlashcardRun before widget navigation');
      }
      
      if (HomePath.matches(uri)) {
        final path = HomePath.fromUri(uri);
        _log.info('Navigating to widget path: ${path.runtimeType} - $path');
        
        // CRITICAL FIX: HomeFlashcardBloc listens to propagateStream, so we must use propagates: true
        // for widget navigation to work properly, especially after app restoration
        final startTime = DateTime.now().millisecondsSinceEpoch;
        
        // Wait briefly to ensure app restoration is complete before navigating
        Future.delayed(Duration(milliseconds: 50), () {
          _log.info('Executing delayed widget navigation after app restoration');
          I<NavigationCubit>().go(path, propagates: true); // CHANGED: propagates: true
          
          // Schedule a check to verify navigation completed
          Future.delayed(Duration(milliseconds: 100), () {
            final endTime = DateTime.now().millisecondsSinceEpoch;
            final newRoute = I<NavigationCubit>().state;
            _log.info('Widget navigation result after ${endTime - startTime}ms: ${newRoute.runtimeType}');
            _log.info('Expected: ${path.runtimeType}, Actual: ${newRoute.runtimeType}');
            
            if (newRoute.runtimeType != path.runtimeType) {
              _log.warning('Widget navigation FAILED - expected ${path.runtimeType} but got ${newRoute.runtimeType}');
              
              // Retry once more with additional delay
              Future.delayed(Duration(milliseconds: 200), () {
                _log.info('Retrying widget navigation due to failure');
                I<NavigationCubit>().go(path, propagates: true);
              });
            }
          });
        });
      } else {
        _log.warning('URI does not match HomePath pattern: $uri');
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
