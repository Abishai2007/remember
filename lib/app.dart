import 'dart:async';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_localized_locales/flutter_localized_locales.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:home_widget/home_widget.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/dialogs/auth_warning_dialog.dart';
import 'package:remem_me/routers/deep_link_handler.dart';
import 'package:remem_me/services/box_manager_service.dart';
import 'package:remem_me/services/home_widget_initializer.dart';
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
  StreamSubscription? _authSubscription;
  bool _authWarningShown = false;

  @override
  void initState() {
    super.initState();

    // Update date immediately on app start to ensure blocs have current date
    DateService().updateToday();

    // Reset auth warning flag on any auth state change
    _authSubscription = I<AuthBloc>().stream.listen((_) {
      _authWarningShown = false;
    });

    WidgetsBinding.instance.addObserver(this);
    if (!kIsWeb) {
      RatingService().countDownToRating();
      // Note: HomeWidget.setAppGroupId is now set earlier in main_config.dart
    }

    // Start background LazyBox preloading after initial UI render
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startBackgroundPreloading();
      _startDeferredHomeWidgetInit();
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

  /// Initialize HomeWidget after Flutter engine is fully stable
  /// This prevents Impeller surface allocation conflicts during startup
  void _startDeferredHomeWidgetInit() async {
    try {
      final success = await HomeWidgetInitializer.initializeDeferred();
      if (success) {
        _log.info('HomeWidget initialization completed successfully');
      } else {
        _log.warning('HomeWidget initialization failed but app continues normally');
      }
    } catch (e, stackTrace) {
      // Defensive exception handling - prevent crashes from HomeWidget issues
      _log.severe('Unexpected error during HomeWidget initialization: $e', e, stackTrace);
      // App continues to function normally regardless of HomeWidget issues
    }
  }

  @override
  Widget build(BuildContext ctx) {
    return ZoomDetector(
      child: ValueListenableBuilder<Box>(
        valueListenable:
            I<Settings>().listenable(keys: [Settings.THEME_MODE]),
        builder: (context, bx, wdg) {
          final themeMode = I<Settings>()
                  .getEnum(Settings.THEME_MODE, ThemeMode.values) ??
              ThemeMode.system;
          return ThemeModeProvider(
            themeMode: themeMode,
            child: MaterialApp.router(
              debugShowCheckedModeBanner: false,
              themeMode: themeMode,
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
              builder: (context, child) {
                final wrappedChild = child ?? const SizedBox.shrink();
                // ReplicationBloc is only registered on mobile (offline-first sync)
                if (kIsWeb || !I.isRegistered<ReplicationBloc>()) {
                  return wrappedChild;
                }
                return BlocListener<ReplicationBloc, ReplicationState>(
                  bloc: I<ReplicationBloc>(),
                  listenWhen: (previous, current) =>
                      current is ReplicationSuspended && !_authWarningShown,
                  listener: (context, state) {
                    _authWarningShown = true;
                    final navContext = outerNavigatorKey.currentContext ?? context;
                    AuthWarningDialog(
                      message: (state as ReplicationSuspended).message,
                    ).show(navContext);
                  },
                  child: wrappedChild,
                );
              },
            ),
          );
        }),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    _log.fine('App.didChangeAppLifecycleState: $state');
    if (state == AppLifecycleState.inactive) {   // hidden -> inactive
      DateService().updateToday();
    }
    if (state == AppLifecycleState.resumed) {
      DateService().updateToday();
      if (!kIsWeb) {
        RatingService().countDownToRating();

        // Safe to call multiple times — native side clears deepLink after first read
        _checkForDeepLinkLaunch();

        if (I<AuthBloc>().state is AccessRemote) {
          final replState = I<ReplicationBloc>().state;
          // Skip sync when auth is suspended to prevent flooding server with 403s
          if (replState is ReplicationSuspended) {
            _log.fine('Skipping sync on resume - auth suspended');
          } else if (replState is ReplicationSuccess) {
            I<ReplicationBloc>().add(RplPolled());
          } else if (replState is ReplicationDirty) {
            I<ReplicationBloc>().add(RplStarted());
          }
        }
      }
      // Trigger subscription updates check (web + AccessLocal only)
      // Mobile + AccessRemote handled by ReplicationBloc listener
      if (kIsWeb || I<AuthBloc>().state is AccessLocal) {
        I<SubscriptionUpdatesBloc>().add(const SubscriptionUpdatesCheck());
      }
    }
  }

  @override
  void dispose() {
    _homeWidgetSubscription?.cancel();
    _authSubscription?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!kIsWeb) {
      _checkForDeepLinkLaunch(); // Safe to call multiple times — native side clears deepLink after first read
      if (Platform.isAndroid) {
        HomeWidget.widgetClicked.listen((uri) {
          _log.fine('_AppState.widgetClicked $uri');
          _launchedFromWidget(uri);
        });
      }
    }
  }

  void _launchedFromWidget(Uri? uri) {
    if (uri != null && uri.scheme == 'app') {
      if (I<HomeFlashcardBloc>().state is FlashcardRun) {
        I<HomeFlashcardBloc>().add(FlashcardCancelled());
        _log.fine('Cancelled FlashcardRun before widget navigation');
      }
      _log.fine('_launchedFromWidget $uri');
      if (HomePath.matches(uri)) {
        I<NavigationCubit>().go(HomePath.fromUri(uri), propagates: true);
      }
    }
  }

  void _checkForDeepLinkLaunch() {
    DeepLinkHandler.initiallyLaunchedFromDeepLink().then((uri) {
      _log.fine('_AppState.initiallyLaunchedFromDeepLink $uri');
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
