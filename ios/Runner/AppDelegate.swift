import UIKit
import Flutter
import workmanager_apple
// import home_widget  // Disabled until widget feature is enabled

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  // Bridge window from scene to AppDelegate for legacy plugin compatibility
  // Plugins like file_selector_ios use UIApplication.shared.delegate?.window
  override var window: UIWindow? {
    get {
      return UIApplication.shared.connectedScenes
        .compactMap { $0 as? UIWindowScene }
        .first?.windows.first
    }
    set {
      // No-op: window is managed by scene delegate
    }
  }

  // Deep link storage (matches Android pattern)
  private var deepLink: String?
  private var methodChannel: FlutterMethodChannel?

  // Flutter 3.38+ required: Initialize plugins and method channels via implicit engine delegate
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    // Register plugins with the new implicit engine pattern
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    // Set up MethodChannel using the engine bridge messenger
    methodChannel = FlutterMethodChannel(
      name: "me.remem.web",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )

    methodChannel?.setMethodCallHandler { [weak self] (call, result) in
      guard let self = self else {
        result(FlutterError(code: "UNAVAILABLE", message: "AppDelegate not available", details: nil))
        return
      }

      switch call.method {
      case "initiallyLaunchedFromDeepLink":
        NSLog("iOS: MethodChannel returning deepLink: \(self.deepLink ?? "nil")")
        result(self.deepLink)
        self.deepLink = nil
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    NSLog("iOS: MethodChannel configured successfully via FlutterImplicitEngineDelegate")
  }

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Note: Plugin registration moved to didInitializeImplicitFlutterEngine (Flutter 3.38+ pattern)

    // Configure background fetch for widget updates (2 hour interval)
    // This ensures updates happen between 2am-4am without excessive battery usage
    // DISABLED: Widget functionality is not yet enabled
    // application.setMinimumBackgroundFetchInterval(TimeInterval(60 * 120))

    // Register WorkManager plugin callback for background isolate
    // DISABLED: WorkManager is only used for widget functionality which is currently disabled
    // Re-enable this when iOS widgets are implemented
    /*
    WorkmanagerPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    */

    // Register HomeWidget background worker for iOS 17+ (if available)
    // DISABLED: Widget functionality is not yet enabled
    /*
    if #available(iOS 17, *) {
      HomeWidgetBackgroundWorker.setPluginRegistrantCallback { registry in
        GeneratedPluginRegistrant.register(with: registry)
      }
    }
    */

    if #available(iOS 10.0, *) {  // for flutter_local_notifications
      UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // Handle universal links (matches Android's handleIntent for ACTION_VIEW)
  override func application(
    _ application: UIApplication,
    continue userActivity: NSUserActivity,
    restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void
  ) -> Bool {
    // Check if this is a universal link
    if userActivity.activityType == NSUserActivityTypeBrowsingWeb,
       let url = userActivity.webpageURL {
      deepLink = url.absoluteString
      NSLog("iOS: Universal link captured: \(deepLink ?? "nil")")
      return true
    }

    return super.application(application, continue: userActivity, restorationHandler: restorationHandler)
  }
}
